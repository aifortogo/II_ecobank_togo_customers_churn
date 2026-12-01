---
  title: "Customer Churn Analytics"
output:
  flexdashboard::flex_dashboard: 
  source_code: https://github.com/rstudio/keras-customer-churn
social: ["twitter", "linkedin"]
runtime: shiny_prerendered
---
  
  ```{r setup}
library(keras)
library(flexdashboard)
library(billboarder)
library(tidyverse)
library(tidyquant)
library(corrr)
library(scales)
library(lime)
library(glue)
library(rsample)
library(recipes)
library(yardstick)
library(readr)
library(ggplot2)
library(forcats)
library(shiny)

# load data and model
load('Data_In/customer_churn.RData')
model_keras <- load_model_hdf5('model/customer_churn.hdf5', compile = FALSE)

# customer scorecard inputs
main_vars <- c('tenure', 'Contract', 'InternetService', 'MonthlyCharges', 
               'OnlineBackup', 'OnlineSecurity', 'DeviceProtection', 
               'TechSupport', 'StreamingMovies', 'PhoneService')
commercial_vars <- c('InternetService', 'OnlineBackup', 'OnlineSecurity', 
                     'DeviceProtection', 'TechSupport', 'StreamingMovies', 
                     'PhoneService')
financial_vars <- c('PaymentMethod')
customer_feature_vars <- c(main_vars, commercial_vars, financial_vars) %>% unique

# transform original dataset
churn_data_raw <- read_csv("Data_In/WA_Fn-UseC_-Telco-Customer-Churn.csv") %>% 
  mutate(
    tenure_range = case_when(
      tenure < 12 ~ '< 1 Yr',
      tenure < 24 ~ '1-2 Yrs',
      tenure < 36 ~ '2-3 Yrs',
      tenure >= 36 ~ 'Over 3 Yrs',
      TRUE ~ 'NA'
    ),
    monthly_charge_range = case_when(
      MonthlyCharges < 20 ~ '< 20 per Month',
      MonthlyCharges < 50 ~ '20-50 per Month',
      MonthlyCharges < 100 ~ '50-100 per Month',
      MonthlyCharges >= 100 ~ 'Over 100 per Month',
      TRUE ~ 'NA'
    )
  )

churn_data_tbl <- churn_data_raw %>%
  drop_na() %>%
  select(Churn, everything())

# --- FIX LIME: Enregistrement dynamique des méthodes pour TOUTES les variantes de classes Keras ---
keras_classes <- c(
  "keras.src.models.sequential.Sequential", 
  "keras.engine.sequential.Sequential", 
  "keras.engine.training.Model",
  "keras_model"
)

for (cl in keras_classes) {
  # Définir le type de modèle
  assign(paste0("model_type.", cl), envir = globalenv(), function(x, ...) {
    "classification"
  })
  
  # Définir la méthode de prédiction (gère le format de matrice requis par Keras)
  assign(paste0("predict_model.", cl), envir = globalenv(), function(x, newdata, type, ...) {
    # Conversion forcée en matrice numérique pour Keras
    mat <- as.matrix(newdata)
    storage.mode(mat) <- "numeric"
    
    # Remplacement de predict_proba par predict() standard
    pred <- predict(object = x, x = mat, verbose = 0)
    
    # Lime attend les probabilités pour chaque classe (Yes / No)
    return(data.frame(Yes = pred[, 1], No = 1 - pred[, 1]))
  })
}
```


Customer Scorecard {data-orientation=rows}
=============================================================================
  
  Sidebar {.sidebar}
-----------------------------------------------------------------------------
  
  #### Customer ID
  
  ```{r}
selectInput('customer_id', NULL, unique(test_tbl_with_ids\$customerID))
```

#### Churn Risk

```{r}
gaugeOutput("churn_risk", width = "220px", height = "130px")
```

```{r, context="server"}
library(shiny)
library(flexdashboard)
library(dplyr)

# --- Partie SERVER (Logique) ---
server <- function(input, output, session) {
  
  output\$churn_risk <- renderGauge({
    # 1. Sécurité : On attend que l'utilisateur sélectionne un ID
    req(input\$customer_id)
    
    selected_customer_id <- input\$customer_id
    
    # 2. Assignation des probabilités validées
    test_tbl_with_ids_predictions <- test_tbl_with_ids %>% 
      mutate(churn_prob = estimates_keras_tbl\$class_prob)
    
    # 3. Filtrer sur le client sélectionné
    customer_tbl <- test_tbl_with_ids_predictions %>% 
      filter(customerID == selected_customer_id)
    
    # 4. Générer la jauge de risque
    gauge(
      value = round(customer_tbl\$churn_prob * 100, digits = 1), 
      min = 0, 
      max = 100,
      gaugeSectors(
        success = c(0, 33),
        warning = c(33, 66),
        danger  = c(66, 100)
      ),
      symbol = "%"
    )
  })
}
```

***
  
  To learn more about the model used by this application, see the blog post [Using Deep Learning With Keras To Predict Customer Churn](https://tensorflow.rstudio.com/blog/keras-customer-churn.html).

***
  
  *Created by:*
  
  ![](images/business-science-logo.png){width=24} [Business Science](https://www.business-science.io/)

![](images/rstudio-logo.png){width=24} [RStudio](https://www.rstudio.com)


Strategies
-----------------------------------------------------------------------------
  
  ```{css}
.value-box .value-output,
.value-box .caption {
  font-size: 24px;
}
```

### Main Strategy

```{r}
valueBoxOutput("main")
```

```{r, context="server"}
output\$main <- renderValueBox({
  req(input\$customer_id)
  
  selected_customer_id <- input\$customer_id
  
  customer_tbl <- test_tbl_with_ids %>% 
    filter(customerID == selected_customer_id)
  
  if (customer_tbl\(tenure <= 9) {       main_strategy <- 'Retain until one year'   } else if (customer_tbl\)tenure > 9 | customer_tbl\(Contract == 'Month-to-month') {       main_strategy <- 'Upsell to annual contract'   } else if (customer_tbl\)tenure > 12 & customer_tbl\(InternetService == 'No') {       main_strategy <- 'Offer internet service'   } else if (customer_tbl\)tenure > 18 & customer_tbl\(MonthlyCharges > 50) {       main_strategy <- 'Offer discount in monthly rate'   } else if (customer_tbl\)tenure > 12 & 
      customer_tbl\$Contract != 'Month-to-month' & 
      ((customer_tbl\$OnlineBackup == 'No' & 
        customer_tbl\$OnlineSecurity == 'No' & 
        customer_tbl\$DeviceProtection == 'No' & 
        customer_tbl\$TechSupport == 'No' & 
        customer_tbl\$StreamingMovies == 'No') 
       | customer_tbl\$PhoneService == 'No')) {
    main_strategy <- 'Offer additional services'
  } else {
    main_strategy <- 'Retain and maintain'
  }
  valueBox("Main Strategy", caption = main_strategy, color = "info")
})
```

### Commercial Strategy

```{r}
valueBoxOutput("commercial")
```

```{r, context="server"}
output\$commercial <- renderValueBox({
  req(input\$customer_id)
  
  selected_customer_id <- input\$customer_id
  
  customer_tbl <- test_tbl_with_ids %>% 
    filter(customerID == selected_customer_id)
  
  if ((customer_tbl\$InternetService == 'DSL' & 
       customer_tbl\$OnlineBackup == 'No' & 
       customer_tbl\$OnlineSecurity == 'No' & 
       customer_tbl\$DeviceProtection == 'No' & 
       customer_tbl\$TechSupport == 'No' & 
       customer_tbl\$StreamingMovies == 'No') 
      | customer_tbl\$PhoneService == 'No') {
    commercial_strategy <- 'Offer additional services'
  } else if (customer_tbl\(InternetService == 'Fiber optic') {       commercial_strategy <- 'Offer tech support and services'   } else if (customer_tbl\)InternetService == 'No') {
    commercial_strategy <- 'Upsell to internet service'
  } else {
    commercial_strategy <- 'Retain and maintain'
  }
  
  valueBox("Commercial Strategy", caption = commercial_strategy, color = "primary")
})
```

### Financial Strategy

```{r}
valueBoxOutput("financial")
```

```{r, context="server"}
output\$financial <- renderValueBox({
  req(input\$customer_id)
  
  selected_customer_id <- input\$customer_id
  
  customer_tbl <- test_tbl_with_ids %>% 
    filter(customerID == selected_customer_id)
  
  if (customer_tbl\$PaymentMethod %in% c('Mailed Check', 'Electronic Check')) {
    financial_strategy <- 'Move to credit card or bank transfer'
  } else {
    financial_strategy <- 'Retain and maintain'
  }
  
  valueBox("Financial Strategy", caption = financial_strategy, color = "warning")
})
```
