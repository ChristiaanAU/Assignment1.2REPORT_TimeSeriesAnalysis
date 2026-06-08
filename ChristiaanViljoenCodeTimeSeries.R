

#1. Save the data as a CSV file
#2. Make the working directory the same place as the data 
#3. read in using below code
#4. transpose it and make it a data frame

# Import CSV and make first column row names
df <- read.csv("BirthsAndFertilityRatesAnnualCSV.csv", 
               header = TRUE,        # First row is column names
               row.names = 1,        # Use first column as row names
               stringsAsFactors = FALSE,
               check.names = FALSE
)

df <- as.data.frame(t(df)) # Looks strange but simply to make the first column the subject


#We only need Total Live Births (TLB) and Total Fertility Rate (TFR) from 1960 to 2024.

TLB <- as.numeric(df$`Total Live-Births`)
TFR <- as.numeric(df$`Total Fertility Rate (TFR)`)

#Although the years have been cut off and it is a simple 1 to length(), it is not confusing
#and should still be simple enough to work with

plot(TFR)
plot(TLB)

#The above has shown me that I literally need to reverse the order of the values so yeah

TLB <- log(TLB) |> rev() 
TFR <- log(TFR) |> rev()

plot(TLB)
plot(TFR)

#just make sure that it is the correct way but otherwise looks good now can work with it
#What is the first thing we shall do?
#Perhaps make sure that there is no NA in the data

TLB |> is.na() |> any()
TFR |> is.na() |> any()

#Both are false so no need to clean the data of NA... now we can work with it


library(tsibble)

years <- 1960:2025

TFR <- data.frame(year = years, TFR = TFR)
TLB <- data.frame(year = years, TLB = TLB)

TFR <- as_tsibble(TFR, index = year)
TLB <- as_tsibble(TLB, index = year)

plot(TFR)
plot(TLB)

######################### TFR model ##########################

library(dplyr)
library(tsibble)
library(feasts)
library(fable)
library(forecast)

#For a baseline model, lets use the following model: 

TFR_model_1 <- TFR |> 
  model(AR = ARIMA(TFR ~ pdq(1,1,1)))

TFR_compmod <- TFR |>
  model(AR = ARIMA(TFR))

TFR_model_1 |> gg_tsresiduals(plot_type = "partial")
TFR_compmod |> gg_tsresiduals(plot_type = "partial")

#As can be seen from the above plot of the residuals, the 12 and 13 
#places of the acf and pacf (both of these graphs) are quite important.
#The plots of the residuals are also somewhat similar but both show
#some correlation in trend and position. Thus, we try the following model.

TFR_model_2 <- TFR |> 
  model(AR = ARIMA(TFR ~ pdq(13,1,0) + 0))

TFR_model_2 |> gg_tsresiduals(plot_type = "partial")

#altough this graph looks way better as the residuals are smaller and both
#the pacf and acf are better in time, it is still possible that the model 
#could be improved by bringing in a seasonal component. 

TFR_model_3 <- TFR |> 
  model(AR = ARIMA(TFR ~ pdq(1,1,0) + PDQ(2,1,0)))

TFR_model_3 |> gg_tsresiduals(plot_type = "partial")

#looking at the output of this model, it is clear that the best explanation
#for the model is TFR_model_2. 


######################### TLB model ##########################


#For a baseline model, lets use the following model: 

TLB_model_1 <- TLB |> 
  model(AR = ARIMA(TLB ~ pdq(1,1,1)))

TLB_compmod <- TLB |> #meaning the best solution the computer finds
  model(AR = ARIMA(TLB))

TLB_model_1 |> gg_tsresiduals(plot_type = "partial")
TLB_compmod |> gg_tsresiduals(plot_type = "partial")

#As can be seen from the above plot of the residuals, the 12 and 13 
#places of the acf and pacf (both of these graphs) are quite important.
#The plots of the residuals are also somewhat similar but both show
#some correlation in trend and position. Thus, we try the following model.

TLB_model_2 <- TLB |> 
  model(AR = ARIMA(TLB ~ pdq(13,1,0) + 0))

TLB_model_2 |> gg_tsresiduals(plot_type = "partial")

#altough this graph looks way better as the residuals are smaller and both
#the pacf and acf are better in time, it is still possible that the model 
#could be improved by bringing in a seasonal component. 

TLB_model_3 <- TLB |> 
  model(AR = ARIMA(TLB ~ pdq(1,1,0) + PDQ(2,1,0)))

TLB_model_3 |> gg_tsresiduals(plot_type = "partial")

#looking at the output of this model, it is clear that the best explanation
#for the model is TLB_model_2. 




######################### TLB forecast ##########################

train_TLB <- TLB |> filter_index("1960" ~ "2012")
test_TLB  <- TLB |> filter_index("2013" ~ "2025")

fit_TLB <- train_TLB |>
  model(AR = ARIMA(TLB ~ pdq(13,1,0) + 0))

fc_TLB <- fit_TLB |> forecast(new_data = test)

accuracy(fc_TLB, test_TLB)

fc_TLB |> autoplot(train_TLB) +
  autolayer(test_TLB, TLB, colour = "black")


######################### TFR forecast ##########################

train_TFR <- TFR |> filter_index("1960" ~ "2012")
test_TFR  <- TFR |> filter_index("2013" ~ "2025")

fit_TFR <- train_TFR |>
  model(AR = ARIMA(TFR ~ pdq(13,1,0) + 0))

fc_TFR <- fit_TFR |> forecast(new_data = test)

accuracy(fc_TFR, test_TFR)

fc_TFR |> autoplot(train_TFR) +
  autolayer(test_TFR, TFR, colour = "black")