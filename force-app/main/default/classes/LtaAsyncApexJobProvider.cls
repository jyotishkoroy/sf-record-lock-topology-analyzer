/**
 * Record Lock Topology Analyzer
 *
 * Copyright (c) 2026 Jyotishko Roy
 * Author: Jyotishko Roy (https://orcid.org/0009-0000-2837-4731)
 * Licensed under the Apache License, Version 2.0. See LICENSE.
 */
public with sharing class LtaAsyncApexJobProvider implements ILtaAsyncJobProvider {
    public List<AsyncApexJob> fetchJobs(DateTime startTime, DateTime endTime, Integer maxJobs) {
        return [
            SELECT Id, ApexClassId, JobType, Status, CreatedDate, ExtendedStatus, ParentJobId
            FROM AsyncApexJob
            WHERE CreatedDate >= :startTime AND CreatedDate <= :endTime
              AND (Status = 'Failed' OR Status = 'Aborted')
            ORDER BY CreatedDate DESC
            LIMIT :maxJobs
        ];
    }
}
