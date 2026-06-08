# Assignment1.2REPORT_TimeSeriesAnalysis

# Time Series Analysis of Singapore Fertility Data

## Overview

This repository contains the code and analysis for a time series modelling project investigating Singapore’s Total Fertility Rate (TFR) and Total Live Births (TLB) from 1960 to 2025. The main objective is to evaluate ARIMA-based forecasting models and assess their performance on a test period (2013–2025).

## Research Question

Which ARIMA-based modelling framework provides the most accurate forecasts of Singapore Total Fertility Rate and Total Live Births from 2013–2025 using historical data from 1960–2012?

## Key Findings

The ARIMA(13,1,0) model performs well in forecasting both TFR and TLB, achieving low forecast error on the test set. However, residual diagnostics indicate remaining autocorrelation, suggesting that not all temporal structure is captured by the model.
