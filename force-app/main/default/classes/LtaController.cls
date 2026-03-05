/**
 * Record Lock Topology Analyzer
 *
 * Copyright (c) 2026 Jyotishko Roy
 * Author: Jyotishko Roy (https://orcid.org/0009-0000-2837-4731)
 * Licensed under the Apache License, Version 2.0. See LICENSE.
 */
public with sharing class LtaController {
    @AuraEnabled(cacheable=true)
    public static LtaModels.AnalysisResponse analyzeAsyncJobs(Integer lookbackDays, Integer maxJobs) {
        LtaSecurity.requireAccess();

        Integer days = (lookbackDays == null || lookbackDays <= 0) ? 7 : Math.min(90, lookbackDays);
        Integer limitJobs = (maxJobs == null || maxJobs <= 0) ? 500 : Math.min(2000, maxJobs);

        LtaAnalyzer analyzer = new LtaAnalyzer(new LtaAsyncApexJobProvider());
        return analyzer.analyzeAsync(DateTime.now().addDays(-days), DateTime.now(), limitJobs);
    }

    @AuraEnabled
    public static LtaModels.ManualResponse analyzeManual(String pastedText) {
        LtaSecurity.requireAccess();
        if (String.isBlank(pastedText)) return new LtaModels.ManualResponse();
        return LtaManualAnalyzer.analyze(pastedText);
    }
}
