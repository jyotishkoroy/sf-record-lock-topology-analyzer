/**
 * Record Lock Topology Analyzer
 *
 * Copyright (c) 2026 Jyotishko Roy
 * Author: Jyotishko Roy (https://orcid.org/0009-0000-2837-4731)
 * Licensed under the Apache License, Version 2.0. See LICENSE.
 */
public with sharing class LtaModels {
    public class LockParseResult {
        @AuraEnabled public Boolean isLockRelated = false;
        @AuraEnabled public List<Id> recordIds = new List<Id>();
        @AuraEnabled public String signature;
    }

    public class LockIncident {
        @AuraEnabled public Id jobId;
        @AuraEnabled public Id apexClassId;
        @AuraEnabled public String jobType;
        @AuraEnabled public String status;
        @AuraEnabled public Datetime createdDate;
        @AuraEnabled public Id recordId;
        @AuraEnabled public String sObjectType;
        @AuraEnabled public String signature;
        @AuraEnabled public String recordUrl;
        @AuraEnabled public String jobUrl;

        public LockIncident(Id jobId, Id apexClassId, String jobType, String status, Datetime createdDate, Id recordId, String signature) {
            this.jobId = jobId;
            this.apexClassId = apexClassId;
            this.jobType = jobType;
            this.status = status;
            this.createdDate = createdDate;
            this.recordId = recordId;
            this.signature = signature;
        }
    }

    public class JobNode {
        @AuraEnabled public Id jobId;
        @AuraEnabled public Id apexClassId;
        @AuraEnabled public String jobType;
        @AuraEnabled public String status;
        @AuraEnabled public Datetime createdDate;

        public static JobNode fromJob(AsyncApexJob j) {
            JobNode n = new JobNode();
            n.jobId = j.Id;
            n.apexClassId = j.ApexClassId;
            n.jobType = j.JobType;
            n.status = j.Status;
            n.createdDate = j.CreatedDate;
            return n;
        }

        public String label() {
            String shortId = String.valueOf(jobId).substring(0, 6) + '…';
            return jobType + ' ' + shortId;
        }
    }

    public class GraphNode {
        @AuraEnabled public String id;
        @AuraEnabled public String label;
        @AuraEnabled public String type; // job | record
        public GraphNode(String id, String label, String type) {
            this.id = id;
            this.label = label;
            this.type = type;
        }
    }

    public class GraphEdge {
        @AuraEnabled public String fromId;
        @AuraEnabled public String toId;
        @AuraEnabled public String type; // locks | spawns
        public GraphEdge(String fromId, String toId, String type) {
            this.fromId = fromId;
            this.toId = toId;
            this.type = type;
        }
    }

    public class TopologyStats {
        @AuraEnabled public Integer nodes = 0;
        @AuraEnabled public Integer edges = 0;
        @AuraEnabled public Integer lockEdges = 0;
        @AuraEnabled public Integer spawnEdges = 0;

        public static TopologyStats from(List<LockIncident> incidents, Topology topo) {
            TopologyStats s = new TopologyStats();
            if (topo != null) {
                s.nodes = topo.nodes == null ? 0 : topo.nodes.size();
                s.edges = topo.edges == null ? 0 : topo.edges.size();
                if (topo.edges != null) {
                    for (GraphEdge e : topo.edges) {
                        if (e.type == 'locks') s.lockEdges++;
                        if (e.type == 'spawns') s.spawnEdges++;
                    }
                }
            }
            return s;
        }
    }

    public class Topology {
        @AuraEnabled public List<GraphNode> nodes;
        @AuraEnabled public List<GraphEdge> edges;
        @AuraEnabled public TopologyStats stats;
    }

    public class Summary {
        @AuraEnabled public Integer totalIncidents;
        @AuraEnabled public Integer uniqueJobs;
        @AuraEnabled public Integer uniqueRecords;
        @AuraEnabled public Map<String, Integer> objectHotspots;
        @AuraEnabled public List<String> recommendations;
    }

    public class AnalysisResponse {
        @AuraEnabled public Datetime startTime;
        @AuraEnabled public Datetime endTime;
        @AuraEnabled public List<LockIncident> incidents;
        @AuraEnabled public Topology topology;
        @AuraEnabled public Summary summary;
    }

    public class ManualResponse {
        @AuraEnabled public List<Id> extractedIds = new List<Id>();
        @AuraEnabled public Map<String, Integer> objectCounts = new Map<String, Integer>();
        @AuraEnabled public List<String> recommendations = new List<String>();
    }
}
