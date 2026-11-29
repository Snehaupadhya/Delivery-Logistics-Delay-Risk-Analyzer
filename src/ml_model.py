import mysql.connector
import pandas as pd
from getpass import getpass

# Connect to MySQL
password = getpass("Enter your MySQL password: ")

connection = mysql.connector.connect(
    host="localhost",
    user="root",
    password=password,
    database="delivery_logistics_analyzer"
)

print("Successfully connected to MySQL!")

# Load the ML feature table
query = "SELECT * FROM ml_features"

df = pd.read_sql(query, connection)

# Display dataset information
print("\nDataset loaded successfully!")
print("Shape:", df.shape)

print("\nFirst 5 records:")
print(df.head())
# Check data types
print("\nData types:")
print(df.dtypes)

# Check missing values
print("\nMissing values:")
print(df.isnull().sum())

# Check target distribution
print("\nTarget distribution:")
print(df["target"].value_counts())

# Close database connection
connection.close()
# Time-based data split

train_df = df[df["order_year"].isin([2015, 2016])]

test_df = df[df["order_year"] == 2017]

future_df = df[df["order_year"] == 2018]

print("\nTime-based data split:")
print("Training records (2015-2016):", len(train_df))
print("Testing records (2017):", len(test_df))
print("Future holdout (Jan 2018):", len(future_df))

print("\nTraining years:", train_df["order_year"].unique())
print("Testing years:", test_df["order_year"].unique())
print("Future years:", future_df["order_year"].unique())

# Define input features
feature_columns = [
    "shipping_mode",
    "category_name",
    "department_name",
    "customer_segment",
    "order_region",
    "market",
    "order_item_quantity",
    "order_item_product_price",
    "order_item_discount_rate",
    "order_month",
    "order_day_of_week"
]

# Separate features (X) and target (y)
X_train = train_df[feature_columns]
y_train = train_df["target"]

X_test = test_df[feature_columns]
y_test = test_df["target"]

X_future = future_df[feature_columns]
y_future = future_df["target"]

print("\nFeature preparation completed!")
print("Training features:", X_train.shape)
print("Testing features:", X_test.shape)
print("Future features:", X_future.shape)


from sklearn.compose import ColumnTransformer
from sklearn.preprocessing import OneHotEncoder, StandardScaler

# Identify categorical and numerical features
categorical_features = [
    "shipping_mode",
    "category_name",
    "department_name",
    "customer_segment",
    "order_region",
    "market"
]

numeric_features = [
    "order_item_quantity",
    "order_item_product_price",
    "order_item_discount_rate",
    "order_month",
    "order_day_of_week"
]

# Create preprocessing pipeline
preprocessor = ColumnTransformer(
    transformers=[
        ("categorical", OneHotEncoder(handle_unknown="ignore"), categorical_features),
        ("numerical", StandardScaler(), numeric_features)
    ]
)

print("\nData preprocessing setup completed!")

from sklearn.pipeline import Pipeline
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import (
    accuracy_score,
    precision_score,
    recall_score,
    f1_score,
    roc_auc_score,
    confusion_matrix,
    classification_report
)

# Create Logistic Regression model pipeline
model = Pipeline(
    steps=[
        ("preprocessor", preprocessor),
        ("classifier", LogisticRegression(max_iter=1000))
    ]
)

print("\nLogistic Regression model created successfully!")

# Train the Logistic Regression model
print("\nTraining Logistic Regression model...")

model.fit(X_train, y_train)

print("Model training completed successfully!")

# Make predictions on test data
y_pred = model.predict(X_test)

# Predict probabilities for ROC-AUC
y_prob = model.predict_proba(X_test)[:, 1]

print("\nPredictions generated successfully!")

# Calculate model performance metrics
accuracy = accuracy_score(y_test, y_pred)
precision = precision_score(y_test, y_pred)
recall = recall_score(y_test, y_pred)
f1 = f1_score(y_test, y_pred)
roc_auc = roc_auc_score(y_test, y_prob)

print("\n========== LOGISTIC REGRESSION RESULTS ==========")
print(f"Accuracy:  {accuracy:.4f}")
print(f"Precision: {precision:.4f}")
print(f"Recall:    {recall:.4f}")
print(f"F1 Score:  {f1:.4f}")
print(f"ROC-AUC:   {roc_auc:.4f}")

print("\nConfusion Matrix:")
print(confusion_matrix(y_test, y_pred))

print("\nClassification Report:")
print(classification_report(y_test, y_pred))

from sklearn.ensemble import RandomForestClassifier

# Create Random Forest pipeline
rf_model = Pipeline(
    steps=[
        ("preprocessor", preprocessor),
        ("classifier", RandomForestClassifier(
            n_estimators=100,
            max_depth=15,
            random_state=42,
            n_jobs=-1
        ))
    ]
)

print("\nTraining Random Forest model...")

# Train model
rf_model.fit(X_train, y_train)

print("Random Forest training completed!")

# Generate predictions
rf_pred = rf_model.predict(X_test)
rf_prob = rf_model.predict_proba(X_test)[:, 1]

print("Random Forest predictions generated!")

# Evaluate Random Forest model
rf_accuracy = accuracy_score(y_test, rf_pred)
rf_precision = precision_score(y_test, rf_pred)
rf_recall = recall_score(y_test, rf_pred)
rf_f1 = f1_score(y_test, rf_pred)
rf_roc_auc = roc_auc_score(y_test, rf_prob)

print("\n========== RANDOM FOREST RESULTS ==========")
print(f"Accuracy:  {rf_accuracy:.4f}")
print(f"Precision: {rf_precision:.4f}")
print(f"Recall:    {rf_recall:.4f}")
print(f"F1 Score:  {rf_f1:.4f}")
print(f"ROC-AUC:   {rf_roc_auc:.4f}")

print("\nConfusion Matrix:")
print(confusion_matrix(y_test, rf_pred))

print("\nClassification Report:")
print(classification_report(y_test, rf_pred))

# Compare both machine learning models

comparison = pd.DataFrame({
    "Model": ["Logistic Regression", "Random Forest"],
    "Accuracy": [accuracy, rf_accuracy],
    "Precision": [precision, rf_precision],
    "Recall": [recall, rf_recall],
    "F1 Score": [f1, rf_f1],
    "ROC-AUC": [roc_auc, rf_roc_auc]
})

print("\n========== MODEL COMPARISON ==========")
print(comparison.to_string(index=False))

# Evaluate Random Forest on future holdout data

future_pred = rf_model.predict(X_future)
future_prob = rf_model.predict_proba(X_future)[:, 1]

future_accuracy = accuracy_score(y_future, future_pred)
future_precision = precision_score(y_future, future_pred)
future_recall = recall_score(y_future, future_pred)
future_f1 = f1_score(y_future, future_pred)
future_roc_auc = roc_auc_score(y_future, future_prob)

print("\n========== JANUARY 2018 HOLDOUT RESULTS ==========")
print("Records:", len(X_future))
print(f"Accuracy:  {future_accuracy:.4f}")
print(f"Precision: {future_precision:.4f}")
print(f"Recall:    {future_recall:.4f}")
print(f"F1 Score:  {future_f1:.4f}")
print(f"ROC-AUC:   {future_roc_auc:.4f}")

print("\nConfusion Matrix:")
print(confusion_matrix(y_future, future_pred))
import joblib
import os

os.makedirs("models", exist_ok=True)

joblib.dump(rf_model, "models/random_forest_model.pkl")

print("\nRandom Forest model saved successfully!")