@isTest
private class AccountServiceTest {
    @isTest static void testCreateAccountSuccess() {
        // Prepare input map
        Map<String, Object> mapInput = new Map<String, Object>();
        mapInput.put('Name', 'Test Account - API');
        mapInput.put('Phone', '1234567890');
        mapInput.put('Website', 'https://example.com');
        mapInput.put('Industry', 'Technology');
        mapInput.put('Type', 'Customer');
        mapInput.put('BillingStreet', '1 Test St');
        mapInput.put('BillingCity', 'Testville');

        Test.startTest();
        Map<String, Object> result = AccountService.createAccount(mapInput);
        Test.stopTest();

        System.assertNotEquals(null, result, 'Result should not be null');
        System.assertEquals(true, (Boolean) result.get('success'), 'Create should succeed');
        Id createdId = (Id) result.get('accountId');
        System.assertNotEquals(null, createdId, 'Account Id should be returned');

        // Verify record exists
        Account acc = [SELECT Id, Name, Phone, Website FROM Account WHERE Id = :createdId LIMIT 1];
        System.assertEquals('Test Account - API', acc.Name);
    }

    @isTest static void testCreateAccountMissingName() {
        Map<String, Object> mapInput = new Map<String, Object>();
        // Name omitted intentionally
        mapInput.put('Phone', '000000');

        Test.startTest();
        Map<String, Object> result = AccountService.createAccount(mapInput);
        Test.stopTest();

        System.assertNotEquals(null, result, 'Result should not be null');
        System.assertEquals(false, (Boolean) result.get('success'), 'Create should fail without Name');
        List<String> errors = (List<String>) result.get('errors');
        System.assert(errors.size() > 0, 'Errors should be returned');
        System.assertEquals('Account Name is required', errors[0]);
    }
}