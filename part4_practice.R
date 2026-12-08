# 심평원 청구자료로 배우는 R
# 4부. 결과까지: 표 쌓기와 모양 바꾸기, Table 1, 결과 저장
# 읽기용 교재: part4_book.html
#
# 사용법
# - 교재를 읽으며 이 스크립트를 위에서부터 차례로 실행한다.
# - Ctrl + Enter: 커서가 있는 줄(이어진 한 덩어리) 실행
# - 실행 결과를 교재 설명과 비교해 보고, 숫자를 바꿔 다시 실행해 보자.
# - 제목 옆 번호는 교재의 절 번호다. Ctrl + Shift + O 로 목차를 볼 수 있다.


# 4부를 시작하며 ====================================================

## 준비: 패키지와 데이터 ----
library(tidyverse)
library(readxl)
library(moonBook)
library(writexl)

excel_path <- "data/hira_erd_practice.xlsx"
t200 <- read_excel(excel_path, sheet = "T200")
t300 <- read_excel(excel_path, sheet = "T300")
t400 <- read_excel(excel_path, sheet = "T400")
t530 <- read_excel(excel_path, sheet = "T530")

dir.create("outputs", showWarnings = FALSE)


# 12 표 쌓기와 모양 바꾸기 =============================================

## 12.1 위아래로 쌓기: bind_rows() ----
claim_early <- t200 %>% filter(RECU_FR_DD <  "20200301") %>% select(MID, JID, RECU_FR_DD)
claim_late  <- t200 %>% filter(RECU_FR_DD >= "20200301") %>% select(MID, JID, RECU_FR_DD)

c(nrow(claim_early), nrow(claim_late))

claim_all <- bind_rows(early = claim_early, late = claim_late, .id = "period")
claim_all %>% count(period)

## 12.2 원내 약제와 원외처방 쌓기 ----
drug_in <- t300 %>%
  filter(DIV_TY_CD == "3") %>%
  select(MID, JID, DIV_CD, AMT) %>%
  mutate(source = "원내(T300)")

drug_out <- t530 %>%
  select(MID, JID, DIV_CD, AMT) %>%
  mutate(source = "원외(T530)")

drug_all <- bind_rows(drug_in, drug_out)
drug_all

drug_all %>%
  group_by(JID, source) %>%
  summarise(amt = sum(AMT), .groups = "drop")

## 12.3 쌓을 때 생기는 문제 ----
bind_rows(
  claim_early %>% head(2),
  claim_late  %>% head(2) %>% mutate(note = "추가 열")
)

# [오류 체험] 일부러 오류를 내는 코드다. 실행해서 오류 메시지를 읽어 보자.
bind_rows(
  claim_early,
  claim_late %>% mutate(MID = as.numeric(MID))
)

## 12.4 긴 표와 넓은 표 ----
t400 %>% select(MID, SICK_TY_CD, SICK_CD) %>% head(5)

## 12.5 넓게 펴기: pivot_wider() ----
sick_wide <- t400 %>%
  select(MID, SICK_TY_CD, SICK_CD) %>%
  pivot_wider(
    names_from   = SICK_TY_CD,
    values_from  = SICK_CD,
    names_prefix = "sick_"
  )

sick_wide

t200 %>%
  mutate(recu_month = month(ymd(RECU_FR_DD))) %>%
  count(SEX_TP_CD, recu_month) %>%
  pivot_wider(
    names_from   = recu_month,
    values_from  = n,
    names_prefix = "m",
    values_fill  = 0
  )

## 12.6 길게 접기: pivot_longer() ----
sum300 <- t300 %>% group_by(MID) %>% summarise(sum300 = sum(AMT))
sum530 <- t530 %>% group_by(MID) %>% summarise(sum530 = sum(AMT))

cost_wide <- t200 %>%
  select(MID) %>%
  left_join(sum300, by = "MID") %>%
  left_join(sum530, by = "MID") %>%
  mutate(sum530 = replace_na(sum530, 0))

head(cost_wide, 3)

cost_long <- cost_wide %>%
  pivot_longer(
    cols      = c(sum300, sum530),
    names_to  = "cost_type",
    values_to = "amount"
  )

head(cost_long, 6)

cost_long %>%
  group_by(cost_type) %>%
  summarise(total = sum(amount), mean = mean(amount))


# 13 논문 Table 1과 결과 저장 ========================================

## 13.1 환자 단위 분석 자료 ----
rx_patient <- t530 %>%
  distinct(JID) %>%
  mutate(any_rx = 1)

pat <- t200 %>%
  arrange(JID, RECU_FR_DD) %>%
  group_by(JID) %>%
  summarise(
    sex       = first(SEX_TP_CD),
    age       = first(PAT_AGE),
    n_claim   = n(),
    total_amt = sum(RVD_RPE_TAMT_AMT)
  ) %>%
  left_join(rx_patient, by = "JID") %>%
  mutate(
    any_rx    = replace_na(any_rx, 0),
    sex       = ifelse(sex == "1", "남", "여"),
    age_group = ifelse(age >= 60, "60세 이상", "60세 미만")
  )

pat

## 13.2 전체 대상자 요약: mytable() ----
mytable(~ age + age_group + n_claim + total_amt + any_rx, data = pat, max.ylev = 2)

## 13.3 집단별 비교 ----
table1 <- mytable(
  sex ~ age + age_group + n_claim + total_amt + any_rx,
  data = pat, max.ylev = 2
)
table1

## 13.4 max.ylev: 숫자인데 범주로 요약되는 문제 ----
mytable(sex ~ age + n_claim + any_rx, data = pat)

## 13.5 Table 1 저장하기 ----
table1_df <- mytable2df(table1)
table1_df

write_excel_csv(table1_df, "outputs/table1_by_sex.csv")

## 13.6 분석 자료 저장하기 ----
write_xlsx(
  list(patient = pat, claim_cost = cost_wide, drug = drug_all),
  path = "outputs/analysis_data.xlsx"
)
excel_sheets("outputs/analysis_data.xlsx")

pat_dated <- pat %>% mutate(index_date = ymd("20200110"))

saveRDS(pat_dated, "outputs/pat.rds")
pat_back <- readRDS("outputs/pat.rds")
class(pat_back$index_date)

write_excel_csv(pat, "outputs/patient.csv")


# 마치며: 한 바퀴를 돌았다 ==============================================

## 실제 연구 스크립트의 모양 ----
# [예시] 교재에서 보여주기만 하는 코드다. 필요할 때 주석을 풀고 실행한다.
# # 00_setup.R ------------------------------------------
# library(tidyverse)
# library(readxl)
# library(moonBook)
# library(writexl)
#
# # 01_load.R -------------------------------------------
# t200 <- read_excel("data/hira_erd_practice.xlsx", sheet = "T200")
# # ... 확인: dim(), glimpse(), n_distinct()
#
# # 02_cohort.R -----------------------------------------
# # 대상자 조건을 filter()로 하나씩, 단계마다 nrow()와 n_distinct(JID) 기록
# # saveRDS(cohort, "outputs/02_cohort.rds")
#
# # 03_variables.R --------------------------------------
# # 상세 테이블을 MID로 요약한 뒤 left_join(), 환자 단위로 summarise()
# # saveRDS(pat, "outputs/03_pat.rds")
#
# # 04_table1.R -----------------------------------------
# # pat <- readRDS("outputs/03_pat.rds")
# # table1 <- mytable(group ~ ., data = pat)
# # write_excel_csv(mytable2df(table1), "outputs/table1.csv")

## 이 책에서 가장 중요했던 질문 ----

## 연습문제 ----
# 문제는 교재를 보고, 풀이를 아래에 써서 실행한다.
