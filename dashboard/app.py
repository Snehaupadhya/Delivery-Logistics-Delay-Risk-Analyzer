
import os
import streamlit as st
import pandas as pd
import plotly.express as px
import joblib


# --------------------------------------------------
# PAGE CONFIGURATION
# --------------------------------------------------

st.set_page_config(
    page_title="Delivery & Logistics Delay Risk Analyzer",
    page_icon="🚚",
    layout="wide"
)


# --------------------------------------------------
# DARK NAVY THEME
# --------------------------------------------------

st.markdown("""
<style>

    .stApp {
        background-color: #0B1120;
        color: #F1F5F9;
    }

    [data-testid="stSidebar"] {
        background-color: #111C32;
    }

   [data-testid="stMetric"] {
    background-color: #17243B;
    padding: 22px;
    border-radius: 14px;
    border: 1px solid #2B4263;
    box-shadow: 0 4px 12px rgba(0, 0, 0, 0.25);
    transition: all 0.3s ease;
}

    [data-testid="stMetricLabel"] {
        color: #94A3B8;
    }

    [data-testid="stMetricValue"] {
        color: #38BDF8;
    }

    h1, h2, h3 {
        color: #F1F5F9;
    }

    .stMarkdown p {
        color: #CBD5E1;
    }

    div[data-testid="stForm"] {
        background-color: #111C32;
        padding: 20px;
        border-radius: 12px;
        border: 1px solid #263957;
    }

    [data-testid="stMultiSelect"] span[data-baseweb="tag"] {
        background-color: #2563EB;
        color: white;
    }

    .stButton button,
    .stFormSubmitButton button {
        background-color: #2563EB;
        color: white;
        border-radius: 8px;
        border: none;
        font-weight: 600;
    }

    .stButton button:hover,
    .stFormSubmitButton button:hover {
        background-color: #1D4ED8;
        color: white;
        border: none;
    }

    [data-testid="stAlert"] {
        border-radius: 10px;
    }

</style>
""", unsafe_allow_html=True)


# Plotly dark theme
px.defaults.template = "plotly_dark"


# --------------------------------------------------
# LOAD DATA AND MODEL
# --------------------------------------------------

BASE_DIR = os.path.dirname(
    os.path.dirname(os.path.abspath(__file__))
)

DATA_PATH = os.path.join(
    BASE_DIR,
    "data",
    "cleaned_supply_chain.csv"
)

MODEL_PATH = os.path.join(
    BASE_DIR,
    "models",
    "random_forest_model.pkl"
)

df = pd.read_csv(DATA_PATH)

rf_model = joblib.load(MODEL_PATH)

# Convert date column
df["order date (DateOrders)"] = pd.to_datetime(
    df["order date (DateOrders)"]
)


# --------------------------------------------------
# DASHBOARD HEADER
# --------------------------------------------------

st.title("🚚 Delivery & Logistics Delay Risk Analyzer")

st.markdown(
    "### Shipment Performance Monitoring & Delay Risk Analysis"
)

st.caption(
    "An interactive analytics dashboard for monitoring shipment "
    "performance and evaluating historical delivery delay patterns."
)

st.divider()


# --------------------------------------------------
# PROJECT OVERVIEW
# --------------------------------------------------

st.subheader("Project Overview")

st.write(
    """
    This dashboard analyzes historical supply chain and delivery data
    to identify delivery performance patterns and assess shipment delay risk.

    It combines SQL analytics, Python, Machine Learning, and interactive
    visualizations to support data-driven logistics decisions.
    """
)


# --------------------------------------------------
# SIDEBAR FILTERS
# --------------------------------------------------

st.sidebar.title("🔍 Dashboard Filters")

selected_status = st.sidebar.multiselect(
    "Delivery Status",
    options=sorted(df["Delivery Status"].dropna().unique()),
    default=sorted(df["Delivery Status"].dropna().unique())
)

selected_shipping = st.sidebar.multiselect(
    "Shipping Mode",
    options=sorted(df["Shipping Mode"].dropna().unique()),
    default=sorted(df["Shipping Mode"].dropna().unique())
)

selected_region = st.sidebar.multiselect(
    "Order Region",
    options=sorted(df["Order Region"].dropna().unique()),
    default=sorted(df["Order Region"].dropna().unique())
)


# Apply filters
filtered_df = df[
    (df["Delivery Status"].isin(selected_status)) &
    (df["Shipping Mode"].isin(selected_shipping)) &
    (df["Order Region"].isin(selected_region))
].copy()


st.sidebar.divider()

st.sidebar.metric(
    "Filtered Shipments",
    f"{len(filtered_df):,}"
)


# --------------------------------------------------
# KEY PERFORMANCE INDICATORS
# --------------------------------------------------

total_shipments = len(filtered_df)

late_shipments = (
    filtered_df["Delivery Status"] == "Late delivery"
).sum()

late_delivery_rate = (
    (late_shipments / total_shipments) * 100
    if total_shipments > 0 else 0
)

average_shipping_days = (
    filtered_df["Days for shipping (real)"].mean()
    if total_shipments > 0 else 0
)


st.subheader("📊 Shipment Performance Overview")

col1, col2, col3, col4 = st.columns(4)

col1.metric(
    "Total Shipments",
    f"{total_shipments:,}"
)

col2.metric(
    "Late Shipments",
    f"{late_shipments:,}"
)

col3.metric(
    "Late Delivery Rate",
    f"{late_delivery_rate:.2f}%"
)

col4.metric(
    "Avg. Shipping Days",
    f"{average_shipping_days:.2f}"
)


# --------------------------------------------------
# CHARTS
# --------------------------------------------------

if filtered_df.empty:

    st.warning(
        "No shipments match the selected filters. "
        "Please select different filter options."
    )

else:

    # ----------------------------------------------
    # DELIVERY STATUS DISTRIBUTION
    # ----------------------------------------------

    st.divider()

    st.subheader("📦 Delivery Status Distribution")

    delivery_status = (
        filtered_df["Delivery Status"]
        .value_counts()
        .reset_index()
    )

    delivery_status.columns = [
        "Delivery Status",
        "Shipment Count"
    ]

    fig = px.pie(
        delivery_status,
        names="Delivery Status",
        values="Shipment Count",
        hole=0.48,
        title="Shipment Distribution by Delivery Status",
        color_discrete_sequence=[
            "#38BDF8",
            "#2563EB",
            "#F59E0B",
            "#EF4444"
        ]
    )

    fig.update_traces(
        textinfo="percent+label",
        textfont_size=12
    )

    fig.update_layout(
        legend_title_text="Delivery Status",
        margin=dict(t=60, b=20, l=20, r=20)
    )

    st.plotly_chart(
        fig,
        use_container_width=True
    )


    # ----------------------------------------------
    # LATE DELIVERY RATE BY SHIPPING MODE
    # ----------------------------------------------

    st.divider()

    st.subheader("🚚 Late Delivery Rate by Shipping Mode")

    shipping_analysis = (
        filtered_df.groupby("Shipping Mode")
        .agg(
            Total_Shipments=("Late_delivery_risk", "count"),
            Late_Shipments=("Late_delivery_risk", "sum")
        )
        .reset_index()
    )

    shipping_analysis["Late Delivery Rate"] = (
        shipping_analysis["Late_Shipments"]
        / shipping_analysis["Total_Shipments"]
        * 100
    )

    fig_shipping = px.bar(
        shipping_analysis,
        x="Shipping Mode",
        y="Late Delivery Rate",
        text="Late Delivery Rate",
        color="Shipping Mode",
        title="Late Delivery Rate Across Shipping Modes",
        color_discrete_sequence=[
            "#38BDF8",
            "#2563EB",
            "#818CF8",
            "#0EA5E9"
        ]
    )

    fig_shipping.update_traces(
        texttemplate="%{text:.2f}%",
        textposition="outside"
    )

    fig_shipping.update_layout(
        yaxis_title="Late Delivery Rate (%)",
        xaxis_title="Shipping Mode",
        showlegend=False,
        margin=dict(t=60, b=30)
    )

    st.plotly_chart(
        fig_shipping,
        use_container_width=True
    )


    # ----------------------------------------------
    # MONTHLY LATE DELIVERY TREND
    # ----------------------------------------------

    st.divider()

    st.subheader("📈 Monthly Late Delivery Trend")

    filtered_df["Order Month"] = (
        filtered_df["order date (DateOrders)"]
        .dt.to_period("M")
        .astype(str)
    )

    monthly_analysis = (
        filtered_df.groupby("Order Month")
        .agg(
            Total_Shipments=("Late_delivery_risk", "count"),
            Late_Shipments=("Late_delivery_risk", "sum")
        )
        .reset_index()
    )

    monthly_analysis["Late Delivery Rate"] = (
        monthly_analysis["Late_Shipments"]
        / monthly_analysis["Total_Shipments"]
        * 100
    )

    fig_monthly = px.line(
        monthly_analysis,
        x="Order Month",
        y="Late Delivery Rate",
        markers=True,
        title="Monthly Late Delivery Rate Over Time"
    )

    fig_monthly.update_traces(
        line=dict(color="#38BDF8", width=3),
        marker=dict(size=7)
    )

    fig_monthly.update_layout(
        xaxis_title="Order Month",
        yaxis_title="Late Delivery Rate (%)",
        margin=dict(t=60, b=30)
    )

    st.plotly_chart(
        fig_monthly,
        use_container_width=True
    )


    # ----------------------------------------------
    # REGIONAL DELIVERY PERFORMANCE
    # ----------------------------------------------

    st.divider()

    st.subheader("🌍 Regional Delivery Performance")

    region_analysis = (
        filtered_df.groupby("Order Region")
        .agg(
            Total_Shipments=("Late_delivery_risk", "count"),
            Late_Shipments=("Late_delivery_risk", "sum")
        )
        .reset_index()
    )

    region_analysis["Late Delivery Rate"] = (
        region_analysis["Late_Shipments"]
        / region_analysis["Total_Shipments"]
        * 100
    )

    region_analysis = region_analysis.sort_values(
        "Late Delivery Rate",
        ascending=False
    )

    fig_region = px.bar(
        region_analysis,
        x="Late Delivery Rate",
        y="Order Region",
        orientation="h",
        color="Late Delivery Rate",
        title="Late Delivery Rate by Order Region",
        text="Late Delivery Rate",
        color_continuous_scale="Blues"
    )

    fig_region.update_traces(
        texttemplate="%{text:.2f}%",
        textposition="outside"
    )

    fig_region.update_layout(
        xaxis_title="Late Delivery Rate (%)",
        yaxis_title="Order Region",
        yaxis=dict(autorange="reversed"),
        coloraxis_showscale=False,
        margin=dict(t=60, b=30)
    )

    st.plotly_chart(
        fig_region,
        use_container_width=True
    )


# --------------------------------------------------
# MACHINE LEARNING SHIPMENT RISK PREDICTION
# --------------------------------------------------

st.divider()

st.header("🤖 Shipment Delay Risk Prediction")

st.write(
    "Enter shipment details to estimate the historical "
    "late-delivery risk using the trained Random Forest model."
)


with st.form("shipment_prediction_form"):

    col1, col2 = st.columns(2)

    with col1:

        shipping_mode = st.selectbox(
            "Shipping Mode",
            [
                "First Class",
                "Same Day",
                "Second Class",
                "Standard Class"
            ]
        )

        category_name = st.selectbox(
            "Product Category",
            sorted(df["Category Name"].dropna().unique())
        )

        department_name = st.selectbox(
            "Department",
            sorted(df["Department Name"].dropna().unique())
        )

        customer_segment = st.selectbox(
            "Customer Segment",
            sorted(df["Customer Segment"].dropna().unique())
        )

        order_region = st.selectbox(
            "Order Region",
            sorted(df["Order Region"].dropna().unique())
        )

        market = st.selectbox(
            "Market",
            sorted(df["Market"].dropna().unique())
        )

    with col2:

        quantity = st.number_input(
            "Order Quantity",
            min_value=1,
            max_value=100,
            value=1
        )

        product_price = st.number_input(
            "Product Price",
            min_value=0.0,
            value=100.0
        )

        discount_rate = st.number_input(
            "Discount Rate",
            min_value=0.0,
            max_value=1.0,
            value=0.0
        )

        order_month = st.selectbox(
            "Order Month",
            list(range(1, 13))
        )

        order_day_of_week = st.selectbox(
            "Order Day of Week",
            list(range(1, 8))
        )

    predict_button = st.form_submit_button(
        "Predict Shipment Risk",
        use_container_width=True
    )


# --------------------------------------------------
# GENERATE SHIPMENT RISK PREDICTION
# --------------------------------------------------

if predict_button:

    input_data = pd.DataFrame([{
        "shipping_mode": shipping_mode,
        "category_name": category_name,
        "department_name": department_name,
        "customer_segment": customer_segment,
        "order_region": order_region,
        "market": market,
        "order_item_quantity": quantity,
        "order_item_product_price": product_price,
        "order_item_discount_rate": discount_rate,
        "order_month": order_month,
        "order_day_of_week": order_day_of_week
    }])

    prediction = rf_model.predict(input_data)[0]

    probability = (
        rf_model.predict_proba(input_data)[0][1] * 100
    )

    st.divider()

    st.subheader("Prediction Result")

    if prediction == 1:

        st.error(
            "⚠️ High Risk: Classified as Late Delivery"
        )

    else:

        st.success(
            "✅ Lower Risk: Not Classified as Late Delivery"
        )

    st.metric(
        "Estimated Late-Delivery Risk Score",
        f"{probability:.2f}%"
    )
    st.progress(probability / 100)

    st.markdown(
    f"<p style='color:#38BDF8; font-size:14px;'>"
    f"Estimated probability of late delivery: {probability:.2f}%"
    f"</p>",
    unsafe_allow_html=True
)

    st.caption(
        "This score is a historical model estimate based on the "
        "selected inputs. It is not a guaranteed real-world forecast.")
    