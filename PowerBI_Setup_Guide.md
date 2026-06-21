# Power BI Dashboard Setup Guide
## Student Academic Performance Analytics — Vignan's IIT

---

## STEP 1: Connect Data to Power BI

**Option A — From Excel (Easiest)**
1. Open Power BI Desktop → **Get Data → Excel Workbook**
2. Select `Student_Analytics_Dataset.xlsx`
3. Check all 4 sheets: `Students`, `Marks`, `Attendance`, `Summary`
4. Click **Load**

**Option B — From MySQL Database**
1. Open Power BI Desktop → **Get Data → MySQL Database**
2. Enter Server: `localhost`, Database: `student_analytics`
3. Select the view/query: run **Q8 (Full Dashboard View)** from `project_queries.sql`
4. Click **Load**

---

## STEP 2: Create Relationships (Model View)

Go to **Model View** and verify these relationships:
- `Students[student_id]` → `Marks[student_id]` (One-to-Many)
- `Students[student_id]` → `Attendance[student_id]` (One-to-Many)

---

## STEP 3: Create Calculated Columns & Measures

In Power BI Desktop → **New Measure** (Home tab):

```DAX
-- Total Marks
Total Marks = Marks[internal] + Marks[external]

-- Pass/Fail
Result = IF([Total Marks] >= 50, "Pass", "Fail")

-- Attendance Percentage
Attendance % = DIVIDE(Attendance[attended], Attendance[total_classes]) * 100

-- Average Total Marks
Avg Marks = AVERAGE(Marks[internal]) + AVERAGE(Marks[external])

-- Pass Percentage
Pass % = 
DIVIDE(
    COUNTROWS(FILTER(Marks, Marks[internal] + Marks[external] >= 50)),
    COUNTROWS(Marks)
) * 100

-- Students with Attendance Shortage
Shortage Count = 
COUNTROWS(
    FILTER(Attendance, 
    DIVIDE(Attendance[attended], Attendance[total_classes]) * 100 < 75)
)
```

---

## STEP 4: Build the Dashboard (6 Visuals)

### Visual 1 — KPI Cards (Top Row)
**Visual type:** Card
- Card 1: `Avg Marks` — label "Avg Total Marks"
- Card 2: `Pass %` — label "Overall Pass Rate"
- Card 3: `Shortage Count` — label "Attendance Shortages"
- Card 4: Count of `student_id` — label "Total Students"

### Visual 2 — Department-wise Avg Marks
**Visual type:** Clustered Bar Chart
- Y-axis: `department` (from Students)
- X-axis: `Avg Marks` (measure)
- Color: by department

### Visual 3 — Pass/Fail by Department
**Visual type:** Stacked Column Chart
- X-axis: `department`
- Y-axis: Count of students
- Legend: `Result` (Pass/Fail)

### Visual 4 — Attendance Heatmap
**Visual type:** Matrix
- Rows: `name`
- Columns: `subject`
- Values: `Attendance %`
- Conditional formatting → Color scale (Red < 75%, Green ≥ 75%)

### Visual 5 — Semester Performance Trend
**Visual type:** Line Chart
- X-axis: `semester`
- Y-axis: `Avg Marks`
- Legend: `department`

### Visual 6 — Top 10 Students Leaderboard
**Visual type:** Table
- Columns: Name, Department, Avg Total Marks, Attendance %
- Sort by Avg Total Marks (descending)
- Show top 10 using visual-level filter

---

## STEP 5: Add Slicers (Filters)

Add these slicers so users can filter the entire dashboard:
- **Department** (Dropdown slicer)
- **Year** (Dropdown slicer)
- **Semester** (Slider slicer)
- **Section** (Dropdown slicer)

---

## STEP 6: Formatting Tips

- Set theme: **View → Themes → Executive**
- Add college name as Text Box: "Vignan's Institute of Information Technology"
- Set dashboard background: Light blue (#EBF5FB)
- Use consistent color palette: Blue (#1F4E79), Green (#1E8449), Red (#C0392B)

---

## Resume Description

> **Student Academic Performance Analytics Dashboard** *(SQL, Power BI)*  
> Designed and implemented a relational database in MySQL with 3 normalized tables storing academic records of 20+ students across 4 departments. Wrote 8 optimized SQL queries for performance analysis including pass/fail rates, subject averages, and attendance tracking. Built an interactive Power BI dashboard with 6 visuals and 4 slicers using DAX measures, enabling real-time academic insights across departments and semesters.

---

*Project by [Your Name] — Vignan's Institute of Information Technology*
