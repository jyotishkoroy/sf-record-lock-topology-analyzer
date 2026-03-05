/**
 * Record Lock Topology Analyzer
 *
 * Copyright (c) 2026 Jyotishko Roy
 * Author: Jyotishko Roy (https://orcid.org/0009-0000-2837-4731)
 * Licensed under the Apache License, Version 2.0. See LICENSE.
 */
public with sharing class LtaLockParser {
    private static final Pattern UNABLE_TO_LOCK_ROW = Pattern.compile('UNABLE_TO_LOCK_ROW', Pattern.CASE_INSENSITIVE);
    private static final Pattern DEADLOCK = Pattern.compile('deadlock', Pattern.CASE_INSENSITIVE);
    private static final Pattern SFID = Pattern.compile('([a-zA-Z0-9]{15,18})');

    public static LtaModels.LockParseResult parse(String extendedStatus) {
        LtaModels.LockParseResult res = new LtaModels.LockParseResult();
        if (String.isBlank(extendedStatus)) return res;

        String s = extendedStatus.trim();
        Boolean lockRelated = UNABLE_TO_LOCK_ROW.matcher(s).find() || DEADLOCK.matcher(s).find();
        if (!lockRelated) return res;

        res.isLockRelated = true;
        res.signature = signatureOf(s);

        Matcher m = SFID.matcher(s);
        while (m.find()) {
            try {
                res.recordIds.add((Id)m.group(1));
            } catch (Exception e) {
                // ignore non-Ids
            }
        }
        return res;
    }

    private static String signatureOf(String s) {
        String normalized = SFID.matcher(s).replaceAll('<ID>');
        if (normalized.length() > 240) normalized = normalized.substring(0, 240) + '…';
        return normalized;
    }
}
