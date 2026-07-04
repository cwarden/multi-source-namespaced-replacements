@IsTest
private class WidgetAdminTest {
	// The Widget_Admin permission set and the ManageWidgets custom permission it
	// enables live in the `unpackaged` directory (unpackagedMetadata), not in the
	// package. apexTestAccess in sfdx-project.json assigns Widget_Admin to the
	// test user, so the running user holds ManageWidgets during these tests.
	@IsTest
	static void test_user_is_granted_manage_widgets_permission() {
		System.assert(FeatureManagement.checkPermission('ManageWidgets'), 'apexTestAccess should assign Widget_Admin, which grants ManageWidgets');
	}

	@IsTest
	static void delete_widget_succeeds_with_manage_permission() {
		Widget__c w = WidgetService.createWidget('SN-DEL');
		WidgetService.deleteWidget(w.Id);
		System.assertEquals(0, [SELECT COUNT() FROM Widget__c WHERE Id = :w.Id], 'widget should be deleted once ManageWidgets is granted');
	}
}
