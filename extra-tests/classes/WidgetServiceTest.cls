@IsTest
private class WidgetServiceTest {
	// Exercises the namespaced custom object/field via WidgetService. This test
	// does not depend on replacements, so it passes whether or not source was
	// staged — it demonstrates the default namespace resolving Widget__c and
	// Serial__c.
	@IsTest
	static void creates_widget_with_serial() {
		Widget__c w = WidgetService.createWidget('SN-001');
		System.assertNotEquals(null, w.Id, 'inserted widget should have an Id');

		Widget__c found = [SELECT Serial__c FROM Widget__c WHERE Id = :w.Id];
		System.assertEquals('SN-001', found.Serial__c, 'Serial__c should round-trip');
	}

	@IsTest
	static void labeled_widget_name_uses_replaced_build_label() {
		Widget__c w = WidgetService.createLabeledWidget('SN-002');
		System.assertEquals('v1.2.3-SN-002', w.Name, 'widget name should combine the replaced build label with the serial');
	}
}
