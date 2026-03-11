import pandas as pd
import joblib
import numpy as np

# 1. Load the trained model and columns
model = joblib.load('sales_model.pkl')
model_columns = joblib.load('model_columns.pkl')

def predict_sales(item_weight, item_visibility, fat_content, item_type, outlet_size, outlet_tier, outlet_type, rating):
    # a. Create a single-row DataFrame for the new product
    input_data = pd.DataFrame([{
        'Item Weight': item_weight,
        'Item Visibility': item_visibility,
        'Item Fat Content': fat_content,
        'Item Type': item_type,
        'Outlet Size': outlet_size,
        'Outlet Location Type': outlet_tier,
        'Outlet Type': outlet_type,
        'Rating': rating
    }])
    
    # b. Apply the same Encoding (Get Dummies) as the training data
    input_encoded = pd.get_dummies(input_data)
    
    # c. Re-index to match the model's expected columns (fills missing dummy columns with 0)
    input_final = input_encoded.reindex(columns=model_columns, fill_value=0)
    
    # d. Predict
    prediction = model.predict(input_final)[0]
    return prediction

# --- TEST YOUR NEW PRODUCT HERE ---
if __name__ == "__main__":
    # Example: A high-visibility, Regular Fat, Chicken (Meat) item in a Tier 2 Medium Supermarket
    new_product_sales = predict_sales(
        item_weight=15.5, 
        item_visibility=0.12, 
        fat_content='High Fat', 
        item_type='Meat', 
        outlet_size='Medium', 
        outlet_tier='Tier 2', 
        outlet_type='Supermarket Type1', 
        rating=4.2
    )
    
    print(f"\n🔮 Predicted Total Sales: {new_product_sales:.2f}")
