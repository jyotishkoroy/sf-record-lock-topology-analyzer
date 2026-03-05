/**
 * Record Lock Topology Analyzer
 *
 * Copyright (c) 2026 Jyotishko Roy
 * Author: Jyotishko Roy (https://orcid.org/0009-0000-2837-4731)
 * Licensed under the Apache License, Version 2.0. See LICENSE.
 */
@IsTest
private class LtaManualAnalyzerTest {
    @IsTest static void extractsIdsAndCounts() {
        String pasted = 'UNABLE_TO_LOCK_ROW ... 001000000000001AAA and 001000000000002AAA';
        LtaModels.ManualResponse resp = LtaManualAnalyzer.analyze(pasted);
        System.assertEquals(2, resp.extractedIds.size());
        System.assert(resp.objectCounts.containsKey('Account') || resp.objectCounts.containsKey('Unknown'));
    }

    @IsTest static void emptyText() {
        LtaModels.ManualResponse resp = LtaManualAnalyzer.analyze('');
        System.assertEquals(0, resp.extractedIds.size());
    }
}
