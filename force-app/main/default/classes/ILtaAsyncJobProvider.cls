/**
 * Record Lock Topology Analyzer
 *
 * Copyright (c) 2026 Jyotishko Roy
 * Author: Jyotishko Roy (https://orcid.org/0009-0000-2837-4731)
 * Licensed under the Apache License, Version 2.0. See LICENSE.
 */
public interface ILtaAsyncJobProvider {
    List<AsyncApexJob> fetchJobs(DateTime startTime, DateTime endTime, Integer maxJobs);
}
