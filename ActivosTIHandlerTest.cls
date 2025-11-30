@isTest
public class ActivosTIHandlerTest {
    
    @isTest
    static void testSetProveedorOnInsertHighValue() {
        // Test inserting an asset with Valor >= 15000
        Activos_de_TI__c asset = new Activos_de_TI__c(
            Name = 'High Value Asset',
            Valor__c = 20000
        );
        
        Test.startTest();
        insert asset;
        Test.stopTest();
        
        // Verify Proveedor was set
        Activos_de_TI__c insertedAsset = [SELECT Proveedor__c FROM Activos_de_TI__c WHERE Id = :asset.Id];
        System.assertEquals('TRAILHEAD SECURITY', insertedAsset.Proveedor__c, 'Proveedor should be set to TRAILHEAD SECURITY');
    }
    
    @isTest
    static void testNoProveedorOnInsertLowValue() {
        // Test inserting an asset with Valor < 15000
        Activos_de_TI__c asset = new Activos_de_TI__c(
            Name = 'Low Value Asset',
            Valor__c = 10000
        );
        
        Test.startTest();
        insert asset;
        Test.stopTest();
        
        // Verify Proveedor was not set
        Activos_de_TI__c insertedAsset = [SELECT Proveedor__c FROM Activos_de_TI__c WHERE Id = :asset.Id];
        System.assertEquals(null, insertedAsset.Proveedor__c, 'Proveedor should not be set for low value assets');
    }
    
    @isTest
    static void testSetProveedorOnUpdateToHighValue() {
        // Create an asset with low value
        Activos_de_TI__c asset = new Activos_de_TI__c(
            Name = 'Test Asset',
            Valor__c = 10000
        );
        insert asset;
        
        // Update value to exceed 15000
        asset.Valor__c = 20000;
        
        Test.startTest();
        update asset;
        Test.stopTest();
        
        // Verify Proveedor was set
        Activos_de_TI__c updatedAsset = [SELECT Proveedor__c FROM Activos_de_TI__c WHERE Id = :asset.Id];
        System.assertEquals('TRAILHEAD SECURITY', updatedAsset.Proveedor__c, 'Proveedor should be set after update');
    }
    
    @isTest
    static void testUpdateToLowValueKeepsExistingProveedor() {
        // Create an asset with high value
        Activos_de_TI__c asset = new Activos_de_TI__c(
            Name = 'Test Asset',
            Valor__c = 20000
        );
        insert asset;
        
        // Update value to be below 15000
        asset.Valor__c = 10000;
        
        Test.startTest();
        update asset;
        Test.stopTest();
        
        // Verify Proveedor remains unchanged
        Activos_de_TI__c updatedAsset = [SELECT Proveedor__c FROM Activos_de_TI__c WHERE Id = :asset.Id];
        System.assertEquals('TRAILHEAD SECURITY', updatedAsset.Proveedor__c, 'Proveedor should remain as TRAILHEAD SECURITY');
    }
    
    @isTest
    static void testBulkInsertHighValueAssets() {
        // Test bulk insert with multiple high value assets
        List<Activos_de_TI__c> assets = new List<Activos_de_TI__c>();
        for (Integer i = 0; i < 200; i++) {
            assets.add(new Activos_de_TI__c(
                Name = 'Bulk Asset ' + i,
                Valor__c = 16000
            ));
        }
        
        Test.startTest();
        insert assets;
        Test.stopTest();
        
        // Verify all have correct Proveedor
        List<Activos_de_TI__c> insertedAssets = [SELECT Proveedor__c FROM Activos_de_TI__c WHERE Id IN :assets];
        for (Activos_de_TI__c asset : insertedAssets) {
            System.assertEquals('TRAILHEAD SECURITY', asset.Proveedor__c, 'All high value assets should have correct Proveedor');
        }
    }
}
