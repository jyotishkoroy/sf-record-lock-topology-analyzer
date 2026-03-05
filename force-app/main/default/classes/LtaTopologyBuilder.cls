/**
 * Record Lock Topology Analyzer
 *
 * Copyright (c) 2026 Jyotishko Roy
 * Author: Jyotishko Roy (https://orcid.org/0009-0000-2837-4731)
 * Licensed under the Apache License, Version 2.0. See LICENSE.
 */
public with sharing class LtaTopologyBuilder {
    public static LtaModels.Topology build(
        List<LtaModels.LockIncident> incidents,
        Map<Id, LtaModels.JobNode> jobNodes,
        Map<Id, Id> parentJobMap
    ) {
        LtaModels.Topology topo = new LtaModels.Topology();
        topo.nodes = new List<LtaModels.GraphNode>();
        topo.edges = new List<LtaModels.GraphEdge>();

        Map<String, LtaModels.GraphNode> nodesByKey = new Map<String, LtaModels.GraphNode>();

        for (Id jobId : jobNodes.keySet()) {
            LtaModels.JobNode j = jobNodes.get(jobId);
            String key = 'JOB:' + String.valueOf(jobId);
            nodesByKey.put(key, new LtaModels.GraphNode(key, j.label(), 'job'));
        }

        for (LtaModels.LockIncident li : incidents) {
            if (li.recordId == null) continue;
            String rKey = 'REC:' + String.valueOf(li.recordId);
            if (!nodesByKey.containsKey(rKey)) {
                String label = (String.isBlank(li.sObjectType) ? 'Record' : li.sObjectType) + ' ' + String.valueOf(li.recordId).substring(0, 5) + '…';
                nodesByKey.put(rKey, new LtaModels.GraphNode(rKey, label, 'record'));
            }
        }

        for (LtaModels.LockIncident li : incidents) {
            if (li.recordId == null) continue;
            topo.edges.add(new LtaModels.GraphEdge('JOB:' + String.valueOf(li.jobId), 'REC:' + String.valueOf(li.recordId), 'locks'));
        }

        for (Id childId : parentJobMap.keySet()) {
            Id parentId = parentJobMap.get(childId);
            if (parentId == null) continue;
            topo.edges.add(new LtaModels.GraphEdge('JOB:' + String.valueOf(parentId), 'JOB:' + String.valueOf(childId), 'spawns'));
        }

        topo.nodes.addAll(nodesByKey.values());
        topo.stats = LtaModels.TopologyStats.from(incidents, topo);
        return topo;
    }
}
