
import pandas as pd

# 1. Load the original dataset
file_path = "data/archive/DataCoSupplyChainDataset.csv"

df = pd.read_csv(file_path, encoding="latin1")

print("Original Dataset Shape:", df.shape)


# 2. Remove unnecessary and sensitive columns
columns_to_drop = [
    "Customer Email",
    "Customer Fname",
    "Customer Lname",
    "Customer Password",
    "Customer Street",
    "Customer Zipcode",
    "Order Zipcode",
    "Product Description",
    "Product Image"
]

df = df.drop(columns=columns_to_drop)


# 3. Convert date columns into datetime format
df["order date (DateOrders)"] = pd.to_datetime(
    df["order date (DateOrders)"]
)

df["shipping date (DateOrders)"] = pd.to_datetime(
    df["shipping date (DateOrders)"]
)


# 4. Check missing values
print("\nMissing Values:")
print(df.isnull().sum()[df.isnull().sum() > 0])


# 5. Check duplicate records
print("\nDuplicate Records:", df.duplicated().sum())


# 6. Display cleaned dataset information
print("\nCleaned Dataset Shape:", df.shape)

print("\nData Cleaning Completed Successfully!")
# 7. Save the cleaned dataset
output_path = "data/cleaned_supply_chain.csv"
df.to_csv(output_path, index=False)

print("\nCleaned dataset saved successfully!")