public with sharing class AIAccountAuditor {
    
    // FIX 1: 'with sharing' enforces record-level sharing rules
    // FIX 2: Bind variables + String.escapeSingleQuotes prevent SOQL Injection
    // FIX 3: Single bulkified SOQL query (WITH USER_MODE) & single DML outside loop
    public static void flagHighValueAccounts(List<Account> incomingAccounts, String industryFilter) {
        if (incomingAccounts == null || incomingAccounts.isEmpty() || String.isBlank(industryFilter)) {
            return;
        }

        Set<Id> accountIds = new Set<Id>();
        for (Account acc : incomingAccounts) {
            if (acc.Id != null) {
                accountIds.add(acc.Id);
            }
        }

        String safeFilter = '%' + String.escapeSingleQuotes(industryFilter.trim()) + '%';

        List<Account> matchedAccounts = [
            SELECT Id, Name, Rating 
            FROM Account 
            WHERE Id IN :accountIds 
              AND Industry LIKE :safeFilter
            WITH USER_MODE
        ];

        for (Account acc : matchedAccounts) {
            acc.Rating = 'Hot';
        }

        if (!matchedAccounts.isEmpty()) {
            update as user matchedAccounts;
        }
    }
}