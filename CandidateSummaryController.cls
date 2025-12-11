public with sharing class CandidateSummaryController {

    // Backing field and public getter for Visualforce
    private List<CandidateRow> rowsBacking;
    public List<CandidateRow> getRows() {
        if (rowsBacking == null) rowsBacking = buildRows();
        return rowsBacking;
    }

    // DTO for the page
    public class CandidateRow {
    public Id candidateId { get; set; }
    public String name { get; set; }
    public String linkedinUrl { get; set; }
    public String trailblazerUrl { get; set; }
    public Decimal overallRating { get; set; }
    public Integer totalCerts { get; set; }
    public Integer totalSkills { get; set; }
    public String topSkillsWithRating { get; set; }
    public Integer totalEvaluatedDays { get; set; }
    public Id lastEvalTaskId { get; set; }
    public String lastEvalTaskName { get; set; }
    public String lastEvalTaskUrl { get; set; }
    public String evaluationStatus { get; set; }

    public CandidateRow() {}
}


    // Main builder method
    private List<CandidateRow> buildRows() {
        List<CandidateRow> result = new List<CandidateRow>();

        // === NOTE:
        // Make sure these child relationship names match your org:
        // Candidate_Skills__r, Candidate_Certifications__r, Daily_Statuses__r
        List<Candidate__c> cands = [
            SELECT Id, First_Name__c, Last_Name__c, LinkedIn_URL__c, Trailblazer_URL__c,
                   Average_Employee_Rating__c,
                   (SELECT Id, Skill__c, Skill__r.Name, Years__c FROM Candidate_Skills__r),
                   (SELECT Id FROM Candidate_Certifications__r),
                   (SELECT Id, Submission_Date__c, Evaluation_Task__c FROM Daily_Statuses__r ORDER BY Submission_Date__c DESC)
            FROM Candidate__c
            WHERE IsDeleted = false
            ORDER BY Last_Name__c NULLS LAST
            LIMIT 200
        ];

        // Pre-cache Evaluation Task names referenced by Daily Status records
        Set<Id> evalTaskIds = new Set<Id>();
        for (Candidate__c c : cands) {
            if (c.Daily_Statuses__r != null) {
                for (Daily_Status__c ds : c.Daily_Statuses__r) {
                    if (ds.Evaluation_Task__c != null) evalTaskIds.add(ds.Evaluation_Task__c);
                }
            }
        }
        Map<Id, Evaluation_Task__c> evalMap = new Map<Id, Evaluation_Task__c>();
        if (!evalTaskIds.isEmpty()) {
            for (Evaluation_Task__c et : [
                SELECT Id, Name FROM Evaluation_Task__c WHERE Id IN :evalTaskIds
            ]) {
                evalMap.put(et.Id, et);
            }
        }

        for (Candidate__c cand : cands) {
            CandidateRow r = new CandidateRow();
            r.candidateId = cand.Id;
            String fn = cand.First_Name__c == null ? '' : cand.First_Name__c;
            String ln = cand.Last_Name__c == null ? '' : cand.Last_Name__c;
            r.name = (fn + ' ' + ln).trim();
            r.linkedinUrl = cand.LinkedIn_URL__c;
            r.trailblazerUrl = cand.Trailblazer_URL__c;
            r.overallRating = cand.Average_Employee_Rating__c;

            r.totalCerts = (cand.Candidate_Certifications__r == null) ? 0 : cand.Candidate_Certifications__r.size();
            r.totalSkills = (cand.Candidate_Skills__r == null) ? 0 : cand.Candidate_Skills__r.size();

            // Top skill logic: find highest numeric value (Years__c used as rating)
            if (cand.Candidate_Skills__r != null && !cand.Candidate_Skills__r.isEmpty()) {
                Integer maxVal = -999999999; // safe sentinel for lowest possible int
                Map<Integer, List<String>> byVal = new Map<Integer, List<String>>();
                for (Candidate_Skill__c cs : cand.Candidate_Skills__r) {
                    Integer val = 0;
                    if (cs.Years__c != null) {
                        // if Years__c is Decimal, round to nearest integer for comparison
                        val = Integer.valueOf(Math.round(cs.Years__c));
                    }
                    String skillName = (cs.Skill__r != null) ? cs.Skill__r.Name :
                        (cs.Skill__c == null ? 'Unknown' : String.valueOf(cs.Skill__c));
                    if (!byVal.containsKey(val)) byVal.put(val, new List<String>());
                    byVal.get(val).add(skillName);
                    if (val > maxVal) maxVal = val;
                }
                if (byVal.containsKey(maxVal)) {
                    List<String> tops = byVal.get(maxVal);
                    List<String> formatted = new List<String>();
                    for (String sname : tops) formatted.add(sname + ' - ' + String.valueOf(maxVal));
                    r.topSkillsWithRating = String.join(formatted, ', ');
                } else {
                    r.topSkillsWithRating = '';
                }
            } else {
                r.topSkillsWithRating = '';
            }

            // Daily status: compute unique evaluated days, last evaluation task and status
            if (cand.Daily_Statuses__r != null && !cand.Daily_Statuses__r.isEmpty()) {
                Set<Date> uniqueDates = new Set<Date>();
                for (Daily_Status__c ds : cand.Daily_Statuses__r) {
                    if (ds.Submission_Date__c != null) uniqueDates.add(ds.Submission_Date__c);
                }
                r.totalEvaluatedDays = uniqueDates.size();

                Daily_Status__c last = cand.Daily_Statuses__r[0]; // ordered DESC in query
                if (last != null && last.Evaluation_Task__c != null && evalMap.containsKey(last.Evaluation_Task__c)) {
                    r.lastEvalTaskId = last.Evaluation_Task__c;
                    r.lastEvalTaskName = evalMap.get(last.Evaluation_Task__c).Name;
                    r.lastEvalTaskUrl = '/lightning/r/Evaluation_Task__c/' + String.valueOf(r.lastEvalTaskId) + '/view';
                } else {
                    r.lastEvalTaskName = '';
                    r.lastEvalTaskUrl = '';
                }

                Date lastDate = last.Submission_Date__c;
                Date today = Date.today();
                Date yesterday = today.addDays(-1);
                if (lastDate == null) {
                    r.evaluationStatus = 'Not Evaluated';
                } else if (lastDate == yesterday) {
                    r.evaluationStatus = 'Under Evaluation';
                } else {
                    r.evaluationStatus = 'Completed';
                }
            } else {
                r.totalEvaluatedDays = 0;
                r.lastEvalTaskName = '';
                r.lastEvalTaskUrl = '';
                r.evaluationStatus = 'Not Evaluated';
            }

            result.add(r);
        }

        return result;
    }
}