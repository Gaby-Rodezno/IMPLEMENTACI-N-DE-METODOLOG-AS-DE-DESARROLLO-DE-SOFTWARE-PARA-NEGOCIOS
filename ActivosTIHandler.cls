public class ActivosTIHandler {
    
    public static void setProveedorForHighValueAssets(List<Activos_de_TI__c> newAssets) {
        for (Activos_de_TI__c asset : newAssets) {
            if (asset.Valor__c != null && asset.Valor__c >= 15000) {
                asset.Proveedor__c = 'TRAILHEAD SECURITY';
            }
        }
    }
    
    public static void updateProveedorForHighValueAssets(List<Activos_de_TI__c> newAssets, Map<Id, Activos_de_TI__c> oldAssetsMap) {
        for (Activos_de_TI__c asset : newAssets) {
            Activos_de_TI__c oldAsset = oldAssetsMap.get(asset.Id);
            
            // Check if Valor__c has changed or is being set for the first time
            if (asset.Valor__c != oldAsset.Valor__c) {
                if (asset.Valor__c != null && asset.Valor__c >= 15000) {
                    asset.Proveedor__c = 'TRAILHEAD SECURITY';
                }
            }
        }
    }
}
