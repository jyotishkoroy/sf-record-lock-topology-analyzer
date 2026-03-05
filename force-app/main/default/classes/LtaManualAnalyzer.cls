/**
 * Record Lock Topology Analyzer
 *
 * Copyright (c) 2026 Jyotishko Roy
 * Author: Jyotishko Roy (https://orcid.org/0009-0000-2837-4731)
 * Licensed under the Apache License, Version 2.0. See LICENSE.
 */
public with sharing class LtaManualAnalyzer {
    private static final Pattern SFID = Pattern.compile('([a-zA-Z0-9]{15,18})');

    public static LtaModels.ManualResponse analyze(String pastedText) {
        LtaModels.ManualResponse resp = new LtaModels.ManualResponse();

        Set<Id> ids = new Set<Id>();
        Matcher m = SFID.matcher(pastedText);
        while (m.find()) {
            try { ids.add((Id)m.group(1)); } catch (Exception e) { }
        }

        resp.extractedIds.addAll(ids);

        LtaIdClassifier classifier = new LtaIdClassifier();
        Map<Id, String> idToType = classifier.classify(ids);

        for (Id rid : ids) {
            String t = idToType.get(rid);
            resp.objectCounts.put(t, (resp.objectCounts.containsKey(t) ? resp.objectCounts.get(t) : 0) + 1);
        }

        if (!ids.isEmpty()) {
            resp.recommendations.add('If many IDs share the same parent, serialize work per parent or partition the workload by parent/external key.');
            resp.recommendations.add('If IDs span multiple objects, check for parent/child update loops and align ordering across paths.');
        } else {
            resp.recommendations.add('No Salesforce IDs detected. Paste 15/18-char IDs or error lines containing IDs.');
        }
        return resp;
    }
}
