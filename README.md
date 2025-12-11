

# **Salesforce Recruitment App – Task 2**

This repository contains the Apex controller and Visualforce page I built for the **Candidate Summary** feature as part of Task 2 in the Salesforce recruitment assignment.

The goal of this task was to display a complete overview of all candidates in a single place, along with their key evaluation metrics, skills, certifications, and activity history.

---

## 🔍 **What This Feature Does**

The **Candidate Summary Page** gives a quick snapshot of each candidate, including:

* Candidate name (clickable link to the record)
* LinkedIn and Trailblazer profile links
* Overall rating (pulled from Review roll-ups)
* Total number of certifications and skills
* The candidate’s **top skill(s)** with the highest rating (supports ties)
* Total number of evaluated days (unique Daily Status submission dates)
* Last evaluation task (with a working hyperlink)
* Current evaluation status:

  * **Under Evaluation** – last submission was yesterday
  * **Completed** – last submission date is older
  * **Not Evaluated** – no daily status records

The page is built using **Visualforce + Apex** and added as a tab inside the Sales app for easy access.

---

## 📁 **Files Included**

| File                             | Description                                                                |
| -------------------------------- | -------------------------------------------------------------------------- |
| `CandidateSummaryController.cls` | Apex controller that prepares all data shown on the Candidate Summary page |
| `Candidate_Summary.page`         | The Visualforce page displaying the summary table                          |
| Metadata files (`.meta.xml`)     | Required by Salesforce for deployment and version control                  |

---

## ⚙️ **How It Works**

1. The Apex controller queries all candidates and their related records.
2. It calculates:

   * Top skill rating
   * Total evaluated days
   * Latest evaluation task
   * Evaluation status
3. The Visualforce page renders the results in a clean and readable table.
4. A Visualforce Tab is created so the page appears inside the Sales app.

---

## 🚀 **How to Use This Code**

1. Upload the Apex class in **Setup → Developer Console**.
2. Add the Visualforce page in **Setup → Visualforce Pages**.
3. Create a Visualforce Tab for the page.
4. Add it to your Sales app using App Manager.
5. Open the **Candidate Summary** tab to view all candidate insights in one dashboard.

---

## 🧩 **Objects Used in This Feature**

* `Candidate__c`
* `Candidate_Skill__c`
* `Candidate_Certification__c`
* `Daily_Status__c`
* `Evaluation_Task__c`
* `Review__c`

---

## 📝 **Evaluation Status Logic**

```
Not Evaluated   → No Daily Status entries  
Under Evaluation → Last submission date = Yesterday  
Completed       → Last submission date is older than yesterday  
```

---

## 📸 Screenshots

All required screenshots for Task 2 (table view, last evaluation task, top skill logic, tested statuses, etc.) are shared separately as part of the submission.

---


