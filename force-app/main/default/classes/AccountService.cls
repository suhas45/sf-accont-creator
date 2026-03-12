public with sharing class AccountService {
    /**
     * Create a single Account record from a map of values.
     * @param accountData Map<String,Object> containing Account fields (Name required)
     * @return Map with keys: success (Boolean), accountId (Id), errors (List<String>)
     */
    @AuraEnabled
    public static Map<String, Object> createAccount(Map<String, Object> accountData) {
        Map<String, Object> mapResult = new Map<String, Object>{
            'success' => false,
            'accountId' => null,
            'errors' => new List<String>()
        };

        try {
            // Basic server-side validation
            if (accountData == null || !accountData.containsKey('Name') || String.isBlank((String) accountData.get('Name'))) {
                ((List<String>) mapResult.get('errors')).add('Account Name is required');
                return mapResult;
            }

            // Build Account record using provided values
            Account acc = new Account();
            String strName = (String) accountData.get('Name');
            acc.Name = strName;

            if (accountData.containsKey('Phone')) acc.Phone = (String) accountData.get('Phone');
            if (accountData.containsKey('Website')) acc.Website = (String) accountData.get('Website');
            if (accountData.containsKey('Industry')) acc.Industry = (String) accountData.get('Industry');
            if (accountData.containsKey('Type')) acc.Type = (String) accountData.get('Type');

            // AnnualRevenue may be String/Number -- handle safely
            if (accountData.containsKey('AnnualRevenue') && accountData.get('AnnualRevenue') != null) {
                try {
                    Object objAR = accountData.get('AnnualRevenue');
                    Decimal decAR;
                    if (objAR instanceof Decimal) {
                        decAR = (Decimal) objAR;
                    } else if (objAR instanceof Double) {
                        decAR = Decimal.valueOf(String.valueOf((Double) objAR));
                    } else {
                        decAR = Decimal.valueOf(String.valueOf(objAR));
                    }
                    acc.AnnualRevenue = decAR;
                } catch (Exception e) {
                    ((List<String>) mapResult.get('errors')).add('AnnualRevenue must be a numeric value');
                    return mapResult;
                }
            }

            // Billing fields
            if (accountData.containsKey('BillingStreet')) acc.BillingStreet = (String) accountData.get('BillingStreet');
            if (accountData.containsKey('BillingCity')) acc.BillingCity = (String) accountData.get('BillingCity');
            if (accountData.containsKey('BillingState')) acc.BillingState = (String) accountData.get('BillingState');
            if (accountData.containsKey('BillingPostalCode')) acc.BillingPostalCode = (String) accountData.get('BillingPostalCode');
            if (accountData.containsKey('BillingCountry')) acc.BillingCountry = (String) accountData.get('BillingCountry');

            // Enforce field- & object-level security by stripping inaccessible fields for create
            List<SObject> listToInsert = new List<SObject>{ acc };
            SObjectAccessDecision decision = Security.stripInaccessible(AccessType.CREATABLE, listToInsert);
            List<SObject> safeRecords = decision.getRecords();

            if (safeRecords.isEmpty()) {
                ((List<String>) mapResult.get('errors')).add('No accessible fields available to create Account.');
                return mapResult;
            }

            // Insert
            Database.SaveResult[] results = Database.insert(safeRecords, false);
            if (results.size() > 0 && results[0].isSuccess()) {
                Id idAcc = results[0].getId();
                mapResult.put('success', true);
                mapResult.put('accountId', idAcc);
                return mapResult;
            } else {
                // Collect DML errors
                for (Database.SaveResult sr : results) {
                    if (!sr.isSuccess()) {
                        for (Database.Error err : sr.getErrors()) {
                            ((List<String>) mapResult.get('errors')).add(err.getMessage());
                        }
                    }
                }
                return mapResult;
            }
        } catch (DmlException dmlEx) {
            ((List<String>) mapResult.get('errors')).add(dmlEx.getMessage());
            return mapResult;
        } catch (Exception ex) {
            ((List<String>) mapResult.get('errors')).add('Unexpected error: ' + ex.getMessage());
            return mapResult;
        }
    }
}