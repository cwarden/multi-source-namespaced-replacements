public with sharing class WidgetService {
	// References the namespaced custom object (Widget__c) and field (Serial__c)
	// by their local names. The default namespace (acme, from sfdx-project.json)
	// resolves them to acme__Widget__c / acme__Serial__c.
	public static Widget__c createWidget(String serial) {
		Widget__c w = new Widget__c(Name = 'W-' + serial, Serial__c = serial);
		insert w;
		return w;
	}

	// Stamps the current build label (a replaced value) onto a Widget so tests
	// can exercise namespace + replacements together.
	public static Widget__c createLabeledWidget(String serial) {
		Widget__c w = new Widget__c(
			Name = BuildInfo.label() + '-' + serial,
			Serial__c = serial
		);
		insert w;
		return w;
	}
}
