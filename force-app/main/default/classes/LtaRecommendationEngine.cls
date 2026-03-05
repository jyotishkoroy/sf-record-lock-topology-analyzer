/**
 * Record Lock Topology Analyzer
 *
 * Copyright (c) 2026 Jyotishko Roy
 * Author: Jyotishko Roy (https://orcid.org/0009-0000-2837-4731)
 * Licensed under the Apache License, Version 2.0. See LICENSE.
 */
public with sharing class LtaRecommendationEngine {
    public static LtaModels.Summary summarizeAndRecommend(List<LtaModels.LockIncident> incidents, LtaModels.Topology topo) {
        LtaModels.Summary s = new LtaModels.Summary();
        s.totalIncidents = incidents.size();
        s.uniqueJobs = uniqueJobs(incidents);
        s.uniqueRecords = uniqueRecords(incidents);
        s.objectHotspots = objectCounts(incidents);
        s.recommendations = new List<String>();

        Integer hotspotObjects = 0;
        for (String k : s.objectHotspots.keySet()) {
            if (s.objectHotspots.get(k) >= 3) hotspotObjects++;
        }

        if (s.uniqueRecords >= 5 || hotspotObjects >= 1) {
            s.recommendations.add('High contention signal: partition work by parent/external key, and serialize chains for hot partitions.');
        } else if (s.uniqueRecords >= 1) {
            s.recommendations.add('Moderate contention: align ordering and reduce parallel writes to the same parent/aggregate records.');
        } else {
            s.recommendations.add('Lock-related failures detected but record IDs were not present. Use Manual Analysis with IDs from logs to improve attribution.');
        }

        s.recommendations.addAll(genericMitigations());
        if (topo != null && topo.stats != null && topo.stats.spawnEdges > 0) {
            s.recommendations.add('Async lineage detected: avoid fan-out branches writing to overlapping parent sets; prefer per-partition serialization.');
        }
        return s;
    }

    private static Integer uniqueJobs(List<LtaModels.LockIncident> incidents) {
        Set<Id> s = new Set<Id>();
        for (LtaModels.LockIncident li : incidents) s.add(li.jobId);
        return s.size();
    }

    private static Integer uniqueRecords(List<LtaModels.LockIncident> incidents) {
        Set<Id> s = new Set<Id>();
        for (LtaModels.LockIncident li : incidents) if (li.recordId != null) s.add(li.recordId);
        return s.size();
    }

    private static Map<String, Integer> objectCounts(List<LtaModels.LockIncident> incidents) {
        Map<String, Integer> c = new Map<String, Integer>();
        for (LtaModels.LockIncident li : incidents) {
            String k = String.isBlank(li.sObjectType) ? 'Unknown' : li.sObjectType;
            c.put(k, (c.containsKey(k) ? c.get(k) : 0) + 1);
        }
        return c;
    }

    private static List<String> genericMitigations() {
        List<String> r = new List<String>();
        r.add('Enforce consistent DML ordering across code paths (e.g., update parents before children; sort IDs before processing).');
        r.add('For Batch Apex: use deterministic ORDER BY and avoid multiple chunks writing the same parent/aggregate.');
        r.add('Break parent/child ping-pong updates with an isolation point (queueable-after-commit) or aggregate updates into one transaction.');
        r.add('Reduce parallelism for hot partitions: stagger schedules, cap concurrent queueables, serialize per partition key.');
        return r;
    }
}
