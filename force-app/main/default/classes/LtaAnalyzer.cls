/**
 * Record Lock Topology Analyzer
 *
 * Copyright (c) 2026 Jyotishko Roy
 * Author: Jyotishko Roy (https://orcid.org/0009-0000-2837-4731)
 * Licensed under the Apache License, Version 2.0. See LICENSE.
 */
public with sharing class LtaAnalyzer {
    private final ILtaAsyncJobProvider provider;

    public LtaAnalyzer(ILtaAsyncJobProvider provider) {
        this.provider = provider;
    }

    public LtaModels.AnalysisResponse analyzeAsync(DateTime startTime, DateTime endTime, Integer maxJobs) {
        List<AsyncApexJob> jobs = provider.fetchJobs(startTime, endTime, maxJobs);

        List<LtaModels.LockIncident> incidents = new List<LtaModels.LockIncident>();
        Set<Id> recordIds = new Set<Id>();
        Map<Id, LtaModels.JobNode> jobNodes = new Map<Id, LtaModels.JobNode>();

        for (AsyncApexJob j : jobs) {
            jobNodes.put(j.Id, LtaModels.JobNode.fromJob(j));
            LtaModels.LockParseResult parsed = LtaLockParser.parse(j.ExtendedStatus);

            if (parsed.isLockRelated) {
                if (parsed.recordIds.isEmpty()) {
                    incidents.add(new LtaModels.LockIncident(j.Id, j.ApexClassId, j.JobType, j.Status, j.CreatedDate, null, parsed.signature));
                } else {
                    for (Id rid : parsed.recordIds) {
                        recordIds.add(rid);
                        incidents.add(new LtaModels.LockIncident(j.Id, j.ApexClassId, j.JobType, j.Status, j.CreatedDate, rid, parsed.signature));
                    }
                }
            }
        }

        LtaIdClassifier classifier = new LtaIdClassifier();
        Map<Id, String> idToType = classifier.classify(recordIds);

        for (LtaModels.LockIncident li : incidents) {
            if (li.recordId != null) {
                li.sObjectType = idToType.get(li.recordId);
                li.recordUrl = '/' + String.valueOf(li.recordId);
            }
            li.jobUrl = '/lightning/setup/AsyncApexJobs/page';
        }

        Map<Id, Id> parentMap = new Map<Id, Id>();
        for (AsyncApexJob j : jobs) if (j.ParentJobId != null) parentMap.put(j.Id, j.ParentJobId);

        LtaModels.Topology topo = LtaTopologyBuilder.build(incidents, jobNodes, parentMap);

        LtaModels.AnalysisResponse resp = new LtaModels.AnalysisResponse();
        resp.startTime = startTime;
        resp.endTime = endTime;
        resp.incidents = incidents;
        resp.topology = topo;
        resp.summary = LtaRecommendationEngine.summarizeAndRecommend(incidents, topo);
        return resp;
    }
}
