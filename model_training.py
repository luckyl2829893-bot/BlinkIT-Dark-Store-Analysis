import pandas as pd
import numpy as np
import matplotlib.pyplot as plt
from sklearn.model_selection import train_test_split
from sklearn.ensemble import RandomForestRegressor
from sklearn.metrics import mean_squared_error, r2_score

def train_sales_model():
    # 1. Load your "Gold Standard" cleaned data
    df = pd.read_csv('Cleaned_Dark_Store_Data.csv')
    
    # 2. Feature Selection: Drop columns that are just names or dates (Noise)
    # Identifiers don't help a machine learn patterns, they just confuse it.
    df_ml = df.drop(['Item Identifier', 'Outlet Identifier', 'Outlet Establishment Year'], axis=1)
    
    # 3. Encoding: Convert text categories into Numbers
    # (Machine Learning models ONLY understand numbers, not words)
    # One-Hot Encoding turns 'Dairy' into a column of 0s and 1s.
    categorical_columns = ['Item Fat Content', 'Item Type', 'Outlet Size', 
                           'Outlet Location Type', 'Outlet Type', 'Customer_Sentiment', 'Is_Perishable']
    df_ml = pd.get_dummies(df_ml, columns=categorical_columns)
    
    # 4. Define Features (X - what we use to predict) and Target (y - what we want to predict)
    X = df_ml.drop('Total Sales', axis=1)
    y = df_ml['Total Sales']
    
    # 5. The Split: Train on 80% of data, hide 20% to Test the model later
    X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.2, random_state=42)
    
    # 6. Initialize & Train the Model (Random Forest is excellent for this data)
    print("🚀 Training the Random Forest Model...")
    model = RandomForestRegressor(n_estimators=100, random_state=42)
    model.fit(X_train, y_train)
    
    # 7. Evaluation: See how well we did
    y_pred = model.predict(X_test)
    rmse = np.sqrt(mean_squared_error(y_test, y_pred))
    r2 = r2_score(y_test, y_pred)
    
    print("\n--- Model Performance ---")
    print(f"Error (RMSE): {rmse:.2f} (Avg units away from actual sales)")
    print(f"Accuracy (R2 Score): {r2:.4f}")

    # 8. Feature Importance: The "Insight" Part
    importances = pd.Series(model.feature_importances_, index=X.columns).sort_values(ascending=False).head(10)
    print("\nTop 10 Sales Drivers:")
    print(importances)

    # 9. Save the model and the columns (needed for one-hot encoding)
    import joblib
    joblib.dump(model, 'sales_model.pkl')
    joblib.dump(X.columns, 'model_columns.pkl')
    print("\n✅ Trained model and columns saved to 'sales_model.pkl' and 'model_columns.pkl'")

if __name__ == "__main__":
    train_sales_model()
