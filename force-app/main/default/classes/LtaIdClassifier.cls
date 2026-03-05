/**
 * Record Lock Topology Analyzer
 *
 * Copyright (c) 2026 Jyotishko Roy
 * Author: Jyotishko Roy (https://orcid.org/0009-0000-2837-4731)
 * Licensed under the Apache License, Version 2.0. See LICENSE.
 */
public with sharing class LtaIdClassifier {
    private final Map<String, String> prefixToSObject;

    public LtaIdClassifier() {
        prefixToSObject = buildPrefixMap();
    }

    public Map<Id, String> classify(Set<Id> ids) {
        Map<Id, String> out = new Map<Id, String>();
        for (Id rid : ids) {
            String prefix = String.valueOf(rid).substring(0, 3);
            out.put(rid, prefixToSObject.containsKey(prefix) ? prefixToSObject.get(prefix) : 'Unknown');
        }
        return out;
    }

    private static Map<String, String> buildPrefixMap() {
        Map<String, String> m = new Map<String, String>();
        Map<String, Schema.SObjectType> g = Schema.getGlobalDescribe();
        for (String name : g.keySet()) {
            Schema.DescribeSObjectResult d = g.get(name).getDescribe();
            String kp = d.getKeyPrefix();
            if (kp != null && !m.containsKey(kp)) m.put(kp, d.getName());
        }
        return m;
    }
}
