


rm(list = ls())
library("viridisLite")
#library("viridis")
library('versions')
library("data.table")
library("stringr")
library("ggplot2")
library("rmarkdown")
library("pander")
library("knitr")
library("caret") 
library("tidyr")
library("gridExtra")
library("grid")
require("VIF")
require("cvTools")
require("marmap")
library("htmltools")
library("vembedr")

#install.packages("xfun", type = "binary")
 

htmlFileName <- "II_ecobank_togo—Customers churn.html"
rmarkdown::render('E:/data/Projects/AI_4_TOGO/usecase_ecobank_TOGO/2_ecobank_togo—Customers churn/computation/R/II_ecobank_togo_customers_churn/ecobank_togo_Customers_churn.Rmd',  
                  encoding = 'UTF-8',
                  output_file=htmlFileName,
                  output_dir="E:/data/Projects/AI_4_TOGO/usecase_ecobank_TOGO/2_ecobank_togo—Customers churn/computation/R/II_ecobank_togo_customers_churn/Data_Out/")




