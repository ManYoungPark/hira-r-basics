# 심평원 청구자료로 배우는 R

건강보험심사평가원(HIRA) 청구자료 구조를 본뜬 교육용 가상 자료로 R 데이터 처리를 배우는 실습 자료입니다.

**교재 사이트: https://ManYoungPark.github.io/hira-r-basics/**

## 시작하기

1. 이 페이지 위쪽의 초록색 **Code** 버튼을 누르고 **Download ZIP**을 선택합니다.
2. 압축을 풀고 `hira_r_practice.Rproj`를 더블클릭해 RStudio를 엽니다.
3. 처음 한 번만 Console에서 패키지를 설치합니다.
   ```r
   install.packages(c("tidyverse", "readxl", "rio", "janitor", "moonBook", "writexl"))
   ```
4. 교재 사이트에서 설명을 읽으며, 같은 번호의 R 스크립트를 위에서부터 차례로 실행합니다 (`Ctrl + Enter`).

## 구성

| 부 | 교재 | 실습 스크립트 | 내용 |
|---|---|---|---|
| 1부. R과 데이터 첫 만남 (1~4장) | [교재 읽기](https://ManYoungPark.github.io/hira-r-basics/part1_book.html) | [`part1_practice.R`](part1_practice.R) | RStudio, 패키지, 데이터 불러오기, head(), glimpse() |
| 2부. 데이터 다루기 1 (5~8장) | [교재 읽기](https://ManYoungPark.github.io/hira-r-basics/part2_book.html) | [`part2_practice.R`](part2_practice.R) | 파이프, select, filter, mutate |
| 3부. 데이터 다루기 2 (9~11장) | [교재 읽기](https://ManYoungPark.github.io/hira-r-basics/part3_book.html) | [`part3_practice.R`](part3_practice.R) | arrange, distinct, group_by, summarise, join |
| 4부. 합치고 바꾸고 내보내기 (12~13장) | [교재 읽기](https://ManYoungPark.github.io/hira-r-basics/part4_book.html) | [`part4_practice.R`](part4_practice.R) | bind_rows, pivot, Table 1, 저장 |

- `data/hira_erd_practice.xlsx`: 실습 자료 (T200 명세서, T300 진료내역, T400 상병, T530 원외처방, 사전)
- `outputs/`: 실습에서 저장하는 파일이 쌓이는 폴더

## 자료에 대해

`data/`의 자료는 교육용으로 만든 가상 자료입니다. 실제 환자나 요양기관 정보는 들어 있지 않습니다.
