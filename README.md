# 🛒 BlinkIT Dark Store Analysis & Sales Prediction

A comprehensive data science project designed to analyze retail sales drivers, standardize categorical product segments, and build a predictive model for future revenue.

## 📊 Business Overview
This project focuses on **Dark Store** retail operations (like BlinkIT). By analyzing historical sales data from across various city tiers and store formats, we identified key factors—like **Item Visibility** and **Tier 2 Market Dominance**—that drive company wealth.

## 🛠️ Tech Stack
- **Languages:** Python (Pandas, NumPy, Scikit-learn)
- **Statistics:** ANOVA testing for categorical significance.
- **Machine Learning:** Random Forest Regressor (R² ~ 0.77).
- **Deployment:** Joblib for model persistence and standalone prediction scripts.

## ⚙️ Key Technical Accomplishments
1. **Scientific Data Cleaning:** 
    - Resolved **1,400+ missing weight values** using a two-step mapping logic (Item Identifier → Item Type Mean).
    - Re-engineered **Item Fat Content** from messy labels into 4 nutritional categories: *Non-Edible*, *Low Fat*, *Regular*, and *High Fat* (using the 3g/8g nutritional threshold).
2. **Statistical Rigor:** 
    - Used **One-Way ANOVA** to prove that while Volume differs by Tier, **Sales Density** is statistically uniform (p=0.98), indicating a highly scalable business model.
3. **Machine Learning Pipeline:** 
    - Developed a production-ready script to train a **Random Forest** model.
    - Automated **Feature Importance** analysis, identifying *Item Weight* and *Visibility* as the top predictors of revenue.
4. **Predictive Tooling:** 
    - Created a standalone `predict_sales.py` script that allows the business to estimate revenue for new product launches before they hit the shelves.

## 📁 Project Structure
- `analysis.ipynb`: The "Scientific Story," covering EDA, Cleaning, and Statistical testing.
- `model_training.py`: The "Engine" that trains and saves the ML model.
- `predict_sales.py`: The "Client Script" for making real-time sales predictions.
- `Dark_Stores-data.csv`: Source raw data.
- `Cleaned_Dark_Store_Data.csv`: Pre-processed, Gold-Standard data for ML/SQL.

---
*Developed as a high-value portfolio project for Retail Data Science roles.*
