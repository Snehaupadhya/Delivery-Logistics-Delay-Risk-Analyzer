# 🚚 Delivery & Logistics Delay Risk Analyzer
## 🚀 Live Demo

Try the interactive dashboard here:

[Launch Delivery & Logistics Delay Risk Analyzer](https://delivery-logistics-delay-risk-analyzer-jzgsvukf5yaznesm2cvmz7.streamlit.app/)

An end-to-end data analytics and machine learning project designed to analyze historical supply chain performance, identify delivery delay patterns, and estimate shipment delay risk.

## 📌 Project Overview

This project combines **MySQL, Python, Machine Learning, and Streamlit** to transform supply chain data into meaningful business insights.

It provides an interactive dashboard for monitoring delivery performance, analyzing operational trends, and evaluating historical shipment delay risk using a Random Forest model.

## 🎯 Project Objectives

- Analyze historical shipment and delivery performance.
- Identify delivery delay patterns across shipping modes and regions.
- Perform SQL-based business analysis.
- Build and evaluate machine learning classification models.
- Develop an interactive dashboard for data visualization.
- Estimate historical late-delivery risk for selected shipment details.

## 🛠️ Technologies Used

- **Python:** Data cleaning, preprocessing, and machine learning.
- **MySQL:** Data storage and SQL analysis.
- **Pandas & NumPy:** Data manipulation.
- **Scikit-learn:** Model development and evaluation.
- **Streamlit:** Interactive dashboard development.
- **Plotly:** Data visualization.
- **Joblib:** Model serialization.

## 📊 Key Dashboard Features

- Shipment performance KPIs.
- Delivery status distribution.
- Late delivery rate by shipping mode.
- Monthly delivery trend analysis.
- Regional delivery performance.
- Interactive dashboard filters.
- Random Forest shipment risk assessment.
## 📸 Dashboard Preview

![Delivery Logistics Dashboard](docs/dashboard1.png)

## 🤖 Machine Learning

Two classification models were developed and evaluated:

1. Logistic Regression
2. Random Forest Classifier

**Random Forest evaluation results:**

| Metric | Test Performance |
|---|---:|
| Accuracy | 69.34% |
| Precision | 85.81% |
| Recall | 55.32% |
| F1 Score | 67.27% |
| ROC-AUC | 73.78% |

A separate January 2018 future holdout evaluation achieved 70.15% accuracy.

The model estimates historical late-delivery classification risk. It should not be interpreted as a guaranteed real-world or pre-dispatch forecast.

## 🗂️ Project Structure

```text
Delivery-Logistics-Delay-Risk-Analyzer/
│
├── dashboard/
│   └── app.py
│
├── data/
│   └── cleaned_supply_chain.csv (not included)
│
├── docs/
├── models/
│   └── random_forest_model.pkl
│
├── notebooks/
├── sql/
│   └── delivery_analysis.sql
│
├── src/
│   ├── data_cleaning.py
│   ├── import_to_mysql.py
│   └── ml_model.py
│
├── .gitignore
└── README.md
```

## 📁 Dataset

The project uses the DataCo Smart Supply Chain dataset.

The original dataset contains 180,519 records. The machine learning dataset contains 172,765 non-canceled shipment records.

Dataset CSV files are excluded from this repository. Download the dataset separately and place the cleaned file at `data/cleaned_supply_chain.csv` before running the dashboard.

## ▶️ Run the Dashboard

Install the required Python libraries, configure your local MySQL database, and ensure the trained model and cleaned dataset are available in their respective folders.

Run:

```bash
python -m streamlit run dashboard/app.py
```

## 📈 Key Learning Outcomes

- Data cleaning and preprocessing.
- SQL querying and business analysis.
- Exploratory data analysis.
- Feature engineering.
- Classification model development.
- Model evaluation and comparison.
- Interactive dashboard development.

## 👩‍💻 Author

**Sneha Upadhyay**

Data Analytics | Python | SQL | Machine Learning | Power BI