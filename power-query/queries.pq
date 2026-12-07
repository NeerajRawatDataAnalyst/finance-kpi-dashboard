// =====================================================================
// Finance KPI Dashboard — Power Query (M)
// Create a text parameter  DataFolder  = "C:\...\finance-kpi-dashboard\data\"
// =====================================================================

// ---------- fnLoadCsv (helper function) ----------
(fileName as text) as table =>
let
    Source   = Csv.Document ( File.Contents ( DataFolder & fileName ),
                 [Delimiter = ",", Encoding = 65001, QuoteStyle = QuoteStyle.Csv] ),
    Promoted = Table.PromoteHeaders ( Source, [PromoteAllScalars = true] )
in
    Promoted

// ---------- DimAccount ----------
let
    Source = fnLoadCsv ( "DimAccount.csv" ),
    Typed  = Table.TransformColumnTypes ( Source, {
               {"AccountKey", Int64.Type}, {"AccountName", type text}, {"AccountClass", type text},
               {"AccountGroup", type text}, {"Sign", Int64.Type}, {"PLOrder", Int64.Type} }, "en-US" ),
    AddType = Table.AddColumn ( Typed, "StatementSide", each if [Sign] = 1 then "Income" else "Expense", type text )
in
    AddType

// ---------- DimBusinessUnit ----------
let
    Source = fnLoadCsv ( "DimBusinessUnit.csv" ),
    Typed  = Table.TransformColumnTypes ( Source, {{"BusinessUnitKey", type text}, {"BusinessUnit", type text}} )
in
    Typed

// ---------- FactActuals ----------
let
    Source = fnLoadCsv ( "FactActuals.csv" ),
    Typed  = Table.TransformColumnTypes ( Source, {
               {"MonthStart", type date}, {"BusinessUnitKey", type text},
               {"AccountKey", Int64.Type}, {"AmountINR", Currency.Type} }, "en-US" ),
    NoZero = Table.SelectRows ( Typed, each [AmountINR] <> null )
in
    NoZero

// ---------- FactBudget ----------
let
    Source = fnLoadCsv ( "FactBudget.csv" ),
    Typed  = Table.TransformColumnTypes ( Source, {
               {"MonthStart", type date}, {"BusinessUnitKey", type text},
               {"AccountKey", Int64.Type}, {"AmountINR", Currency.Type} }, "en-US" )
in
    Typed

// ---------- FactWorkingCapital ----------
let
    Source = fnLoadCsv ( "FactWorkingCapital.csv" ),
    Typed  = Table.TransformColumnTypes ( Source, {
               {"MonthStart", type date},
               {"AccountsReceivableINR", Currency.Type}, {"InventoryINR", Currency.Type},
               {"AccountsPayableINR", Currency.Type}, {"OperatingCashFlowINR", Currency.Type},
               {"InvestingCashFlowINR", Currency.Type}, {"FinancingCashFlowINR", Currency.Type},
               {"ClosingCashINR", Currency.Type} }, "en-US" ),
    NetWC  = Table.AddColumn ( Typed, "NetWorkingCapitalINR",
               each [AccountsReceivableINR] + [InventoryINR] - [AccountsPayableINR], Currency.Type )
in
    NetWC

// ---------- PLLayout (disconnected table for the custom P&L matrix) ----------
let
    Source = #table (
        type table [LineOrder = Int64.Type, Line = text, IsSubtotal = logical],
        {
            {1,  "Revenue",                     false},
            {2,  "Cost of Goods Sold",          false},
            {3,  "Gross Profit",                true },
            {4,  "Operating Expenses",          false},
            {5,  "EBITDA",                      true },
            {6,  "Depreciation & Amortisation", false},
            {7,  "EBIT",                        true },
            {8,  "Finance Costs",               false},
            {9,  "Tax",                         false},
            {10, "Net Profit",                  true }
        } )
in
    Source
