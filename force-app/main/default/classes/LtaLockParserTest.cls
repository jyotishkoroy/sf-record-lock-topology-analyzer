/**
 * Record Lock Topology Analyzer
 *
 * Copyright (c) 2026 Jyotishko Roy
 * Author: Jyotishko Roy (https://orcid.org/0009-0000-2837-4731)
 * Licensed under the Apache License, Version 2.0. See LICENSE.
 */
@IsTest
private class LtaLockParserTest {
    @IsTest static void parsesUnableToLockRowWithId() {
        String msg = 'UNABLE_TO_LOCK_ROW: unable to obtain exclusive access to this record: 001000000000001AAA';
        LtaModels.LockParseResult r = LtaLockParser.parse(msg);
        System.assertEquals(true, r.isLockRelated);
        System.assertEquals(1, r.recordIds.size());
        System.assertNotEquals(null, r.signature);
    }

    @IsTest static void parsesDeadlockNoId() {
        String msg = 'System.DmlException: deadlock detected while waiting for resource';
        LtaModels.LockParseResult r = LtaLockParser.parse(msg);
        System.assertEquals(true, r.isLockRelated);
        System.assertEquals(0, r.recordIds.size());
    }

    @IsTest static void ignoresNonLockErrors() {
        String msg = 'System.DmlException: Insert failed. FIELD_CUSTOM_VALIDATION_EXCEPTION';
        LtaModels.LockParseResult r = LtaLockParser.parse(msg);
        System.assertEquals(false, r.isLockRelated);
    }
}
