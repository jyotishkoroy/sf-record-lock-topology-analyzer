/**
 * Record Lock Topology Analyzer
 *
 * Copyright (c) 2026 Jyotishko Roy
 * Author: Jyotishko Roy (https://orcid.org/0009-0000-2837-4731)
 * Licensed under the Apache License, Version 2.0. See LICENSE.
 */
@IsTest
private class LtaAnalyzerTest {
    private class MockProvider implements ILtaAsyncJobProvider {
        public List<AsyncApexJob> fetchJobs(DateTime startTime, DateTime endTime, Integer maxJobs) {
            List<AsyncApexJob> jobs = new List<AsyncApexJob>();

            AsyncApexJob j1 = new AsyncApexJob();
            j1.Id = (Id)'707000000000001AAA';
            j1.JobType = 'Queueable';
            j1.Status = 'Failed';
            j1.CreatedDate = System.now().addMinutes(-10);
            j1.ExtendedStatus = 'UNABLE_TO_LOCK_ROW: unable to obtain exclusive access to this record: 001000000000001AAA';
            jobs.add(j1);

            AsyncApexJob j2 = new AsyncApexJob();
            j2.Id = (Id)'707000000000002AAA';
            j2.JobType = 'Queueable';
            j2.Status = 'Failed';
            j2.CreatedDate = System.now().addMinutes(-9);
            j2.ParentJobId = j1.Id;
            j2.ExtendedStatus = 'UNABLE_TO_LOCK_ROW: unable to obtain exclusive access to this record: 001000000000001AAA';
            jobs.add(j2);

            return jobs;
        }
    }

    @IsTest static void buildsTopologyAndRecommendations() {
        LtaAnalyzer a = new LtaAnalyzer(new MockProvider());
        LtaModels.AnalysisResponse resp = a.analyzeAsync(System.now().addDays(-1), System.now(), 50);
        System.assertNotEquals(null, resp);
        System.assert(resp.incidents.size() > 0);
        System.assertNotEquals(null, resp.topology);
        System.assertNotEquals(null, resp.summary);
        System.assert(resp.summary.recommendations.size() > 0);
    }
}
