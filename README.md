# 💰 Finance KPI Dashboard — Power BI

![Power BI](https://img.shields.io/badge/Power%20BI-F2C811?style=flat&logo=powerbi&logoColor=black)
![DAX](https://img.shields.io/badge/DAX-P%26L%20%7C%20Variance-1AAB40?style=flat)
![Power Query](https://img.shields.io/badge/Power%20Query-M-12239E?style=flat)
![Finance](https://img.shields.io/badge/Domain-FP%26A-0B3D2E?style=flat)

A CFO-level financial performance report that compares **actuals with budget and prior year** across a full P&L, and tracks **cost control, cash and working capital** (DSO, DIO, DPO and the cash conversion cycle) for three business units.

---

## 🧾 Project Summary

| | |
|---|---|
| **Project Name** | Finance KPI Dashboard |
| **Tools / Technologies** | Power BI Desktop, Power BI Service, DAX, Power Query (M), Financial Data Modelling, CSV / Excel, Git |
| **Role** | BI Architect · Semantic Modelling & Power BI Development |
| **Domain** | Finance / FP&A |
| **Data** | 16 GL accounts · 3 business units · monthly Actuals & Budget (1,680 rows each) · working-capital balances · Jan 2024 – Nov 2026 |

### Description
The finance team spent days each month building variance packs in Excel. This report automates the monthly review. **P&L Performance** shows Revenue, Gross Margin, EBITDA and Net Profit against budget and PY, with a Revenue → Net Profit waterfall and a summary P&L matrix. **Cost Control & Cash** shows opex variance by cost group, the cash balance trend and working-capital days. Amounts are in **INR (₹ Lakh / Crore)**.

---

## 📸 Report Snapshots

### Page 1 — P&L Performance
![P&L Performance](images/1-pnl.png)

### Page 2 — Cost Control & Cash
![Cost Control & Cash](images/2-cost-cash.png)

---

## 🛠️ Responsibilities

- Worked with the FP&A team to define the **P&L hierarchy** (Revenue → Gross Profit → EBITDA → EBIT → Net Profit) and the KPI set.
- Modelled **Actuals and Budget as two fact tables** sharing `DimDate`, `DimAccount` and `DimBusinessUnit`, so variances compute at any level.
- Used a **sign convention** (`DimAccount[Sign]`) so a single signed-amount measure produces correct subtotals and **favourable / adverse variances** for both revenue and cost lines.
- Built a **custom P&L layout table** with a `SWITCH`-based measure to show subtotal rows (Gross Profit, EBITDA, EBIT) in the correct order in a matrix.
- Built a **waterfall bridge** from Revenue to Net Profit, plus diverging bar charts for opex variance by cost group.
- Wrote working-capital measures (**DSO, DIO, DPO, cash conversion cycle**) and semi-additive closing-cash measures with `LASTNONBLANKVALUE`.
- Added Indian number formatting (₹ L / Cr) through label measures, and colour-coded variances (green = favourable).
- Reconciled report totals with the trial balance every month before publishing.

---

## 🗂️ Data Model

```mermaid
erDiagram
    DimDate ||--o{ FactActuals : "MonthStart"
    DimDate ||--o{ FactBudget : "MonthStart"
    DimDate ||--o{ FactWorkingCapital : "MonthStart"
    DimAccount ||--o{ FactActuals : "AccountKey"
    DimAccount ||--o{ FactBudget : "AccountKey"
    DimBusinessUnit ||--o{ FactActuals : "BusinessUnitKey"
    DimBusinessUnit ||--o{ FactBudget : "BusinessUnitKey"
    PLLayout }o..o{ DimAccount : "disconnected (SWITCH)"
```

- `DimAccount` holds the account class, cost group, P&L sort order and a **Sign** (+1 revenue, −1 cost).
- `PLLayout` is a disconnected table that drives the custom P&L matrix rows.
- Balance-sheet style values (cash, AR, inventory, AP) are **semi-additive**: the last value in the period is shown.

---

## 🧮 Key DAX Measures

```DAX
Signed Actual = SUMX ( FactActuals, FactActuals[AmountINR] * RELATED ( DimAccount[Sign] ) )
Signed Budget = SUMX ( FactBudget,  FactBudget[AmountINR]  * RELATED ( DimAccount[Sign] ) )

Net Profit = CALCULATE ( [Signed Actual], REMOVEFILTERS ( DimAccount ) )

Variance (Fav/Adv) = [Signed Actual] - [Signed Budget]      -- positive = favourable

PL Amount =
SWITCH ( SELECTEDVALUE ( PLLayout[Line] ),
    "Revenue", [Revenue],  "Gross Profit", [Gross Profit],
    "EBITDA", [EBITDA],    "Net Profit", [Net Profit] )

Closing Cash = LASTNONBLANKVALUE ( DimDate[Month Start], SUM ( FactWorkingCapital[ClosingCashINR] ) )
```

The full measure library is in [`dax/measures.dax`](dax/measures.dax). The M queries are in [`power-query/queries.pq`](power-query/queries.pq).

---

## 💡 Key Insights

| # | Insight | Business Action |
|---|---|---|
| 1 | 2026 YTD revenue is **₹61.75 Cr, up 13.5% YoY**, but **5.3% below budget**. | Budget growth assumptions were too aggressive; re-forecast H2 by business unit. |
| 2 | **Net profit is 15.5% below budget (₹7.47 Cr)**. The shortfall is larger than revenue's because costs did not flex down. | Introduce flexible budgeting for variable costs. |
| 3 | **Marketing and Technology are over budget**, while Personnel, Facilities and G&A are under. | Tie marketing spend to campaign ROI and review software licences. |
| 4 | EBITDA margin improved to **18.9%** from 16.9% PY despite the revenue miss. | Protect the margin gains through procurement and pricing discipline. |
| 5 | The cash conversion cycle is **67 days** (DSO 48, DIO 57, DPO 38). | Tighten collections and optimise inventory to release working capital. |

---

## 🧗 Challenges & How I Solved Them

| Challenge | Solution |
|---|---|
| **Costs are stored as positive numbers**, so simple sums gave wrong subtotals and variance colours. | Added a `Sign` attribute to `DimAccount` and built every subtotal from one signed measure, so favourable is always positive. |
| **A standard matrix cannot show subtotal rows** (Gross Profit, EBITDA) between account groups. | Created a disconnected `PLLayout` table and a `SWITCH` measure that returns the right calculation per row, sorted by a line-order column. |
| **Two fact tables (Actual, Budget) at the same grain.** | Kept them separate with conformed dimensions instead of unpivoting, which keeps measures simple and supports future scenarios (Forecast). |
| **Balance-sheet values cannot be summed** across months. | Used `LASTNONBLANKVALUE` so cash and working-capital figures show the period-end position. |
| **Indian number formats** (Lakh / Crore) are not built in, and format-string scaling only works in thousands. | Wrote a label measure that scales values and adds ₹ L / ₹ Cr suffixes for cards and data labels. |

---

## 🎯 Key Takeaways

- **Finance models need sign discipline:** one signed base measure removes a whole class of variance errors.
- **Disconnected tables plus SWITCH** let Power BI show statement-style layouts that finance users expect.
- **Flow and stock metrics behave differently:** P&L lines sum over time; balances do not.
- **Variance reporting is about direction:** colour by *favourable or adverse*, not by positive or negative.
- **Reconcile with the ledger** before every release; finance users trust what ties out.

---

## 🧰 Tech Used

| Category | Tools |
|---|---|
| BI & Visualisation | Power BI Desktop, Power BI Service (waterfall, matrix, diverging bars) |
| Data Preparation | Power Query (M), CSV / Excel |
| Modelling & Calculation | Multi-fact star schema, DAX (signed measures, SWITCH layouts, LASTNONBLANKVALUE, time intelligence) |
| Version Control | Git & GitHub |

---

## 📁 Repository Structure

```
finance-kpi-dashboard/
├── data/                  # Accounts, BUs, Actuals, Budget, Working capital
├── dax/measures.dax       # Full DAX measure library
├── power-query/queries.pq # Power Query (M) scripts incl. PLLayout table
├── images/                # Report page snapshots
└── README.md
```

## ▶️ How to Use
1. Clone the repository.
2. In Power BI Desktop, set the `DataFolder` parameter to the local `data/` path. The queries are in `power-query/queries.pq`.
3. Create the measures from `dax/measures.dax`, then sort `PLLayout[Line]` by `PLLayout[LineOrder]`.

> **Note:** The dataset is synthetic and was generated for portfolio purposes. It contains no real company financials.

---
<sub>Part of the <a href="https://github.com/NeerajRawatDataAnalyst">Neeraj Rawat — Data & AI Architecture portfolio</a> (BI & Semantic Modelling track).</sub>
