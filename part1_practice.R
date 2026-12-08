# 심평원 청구자료로 배우는 R
# 1부. 처음 R을 켠 날: RStudio, 패키지, 데이터 불러오기, 첫 확인
# 읽기용 교재: part1_book.html
#
# 사용법
# - 교재를 읽으며 이 스크립트를 위에서부터 차례로 실행한다.
# - Ctrl + Enter: 커서가 있는 줄(이어진 한 덩어리) 실행
# - 실행 결과를 교재 설명과 비교해 보고, 숫자를 바꿔 다시 실행해 보자.
# - 제목 옆 번호는 교재의 절 번호다. Ctrl + Shift + O 로 목차를 볼 수 있다.


# 이 책을 시작하며 ===================================================

## 이 책의 실습 자료 ----

## 이 책을 읽는 방법 ----

# 1 RStudio 첫 만남 ==============================================

## 1.1 R과 RStudio는 무엇이 다른가 ----

## 1.2 RStudio의 네 창 ----

## 1.3 프로젝트로 시작하기 ----
# [예시] 교재에서 보여주기만 하는 코드다. 필요할 때 주석을 풀고 실행한다.
# getwd()

## 1.4 꼭 알아야 할 단축키 ----

## 1.5 첫 코드 실행해 보기 ----
1 + 1
age <- 55
age
age + 10

# 60세 이상 기준: 연구계획서 3.2절
age >= 60


# 2 패키지 설치와 불러오기 ==============================================

## 2.1 패키지란 무엇인가 ----

## 2.2 패키지 설치하기 ----
# [예시] 교재에서 보여주기만 하는 코드다. 필요할 때 주석을 풀고 실행한다.
# install.packages(c("tidyverse", "readxl", "rio", "janitor", "moonBook"))

## 2.3 패키지 불러오기 ----
library(tidyverse)
library(readxl)

## 2.4 패키지::함수 형태 ----
# [예시] 교재에서 보여주기만 하는 코드다. 필요할 때 주석을 풀고 실행한다.
# rio::import("data/hira_erd_practice.xlsx", sheet = "T200")

## 2.5 오류가 났을 때 ----
# [오류 체험] 일부러 오류를 내는 코드다. 실행해서 오류 메시지를 읽어 보자.
library(readxll)

# [예시] 교재에서 보여주기만 하는 코드다. 필요할 때 주석을 풀고 실행한다.
# read_excel("data/hira_erd_practice.xlsx")
# # Error in read_excel(...) : could not find function "read_excel"


# 3 데이터 불러오기 ==================================================

## 3.1 파일이 어디 있는지 먼저 확인한다 ----
excel_path <- "data/hira_erd_practice.xlsx"
file.exists(excel_path)

## 3.2 시트 이름 확인하기 ----
excel_sheets(excel_path)

## 3.3 시트를 하나씩 불러오기 ----
t200 <- read_excel(excel_path, sheet = "T200")
t300 <- read_excel(excel_path, sheet = "T300")
t400 <- read_excel(excel_path, sheet = "T400")
t530 <- read_excel(excel_path, sheet = "T530")

t200

## 3.4 변수 사전도 데이터다 ----
dict <- read_excel(excel_path, sheet = "사전")
dict

## 3.5 숫자처럼 보이는 문자: 앞자리 0을 지켜라 ----
as.numeric("031")

## 3.6 한 함수로 무엇이든 읽기: rio::import() ----
t200_rio <- rio::import(excel_path, sheet = "T200")
dim(t200_rio)


# 4 데이터 첫 확인 ==================================================

## 4.1 왜 바로 분석하지 않는가 ----

## 4.2 head(): 앞의 몇 행만 보기 ----
head(t200)

head(t200, n = 3)
tail(t200, n = 3)

## 4.3 크기 확인: nrow(), ncol(), dim() ----
nrow(t200)
ncol(t200)
dim(t200)

## 4.4 열 이름 확인: names() ----
names(t200)

## 4.5 구조를 한눈에: glimpse()와 str() ----
glimpse(t200)

str(t200)

## 4.6 숫자 열 요약: summary() ----
summary(t200$PAT_AGE)
summary(t200$RVD_RPE_TAMT_AMT)

## 4.7 범주 열 세기: table()과 count() ----
table(t200$SEX_TP_CD)
table(t200$FOM_TP_CD)

count(t200, SEX_TP_CD)

## 4.8 명세서 수와 환자 수는 다르다 ----
nrow(t200)
n_distinct(t200$MID)
n_distinct(t200$JID)

count(t200, JID)

nrow(t300)
n_distinct(t300$MID)

## 4.9 빠진 값 확인 ----
colSums(is.na(t200))

## 4.10 데이터 문진표 ----

## 4.11 연습문제 ----
# 문제는 교재를 보고, 풀이를 아래에 써서 실행한다.




## 4.12 다음 장에서는 ----
