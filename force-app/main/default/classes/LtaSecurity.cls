/**
 * Record Lock Topology Analyzer
 *
 * Copyright (c) 2026 Jyotishko Roy
 * Author: Jyotishko Roy (https://orcid.org/0009-0000-2837-4731)
 * Licensed under the Apache License, Version 2.0. See LICENSE.
 */
public with sharing class LtaSecurity {
    private static final String PERM_NAME = 'LTA_View';

    public static void requireAccess() {
        if (!FeatureManagement.checkPermission(PERM_NAME)) {
            AuraHandledException ex = new AuraHandledException('Access denied. Assign permission set "LockTopologyAnalyzer Admin" to use this app.');
            ex.setMessage('Access denied. Assign permission set "LockTopologyAnalyzer Admin" to use this app.');
            throw ex;
        }
    }
}
