public with sharing class BuildInfo {
	// '@@BUILD_LABEL@@' is replaced at stage time from config/build-label.txt
	// (a `replaceWithFile` replacement in sfdx-project.json).
	public static String label() {
		return '@@BUILD_LABEL@@';
	}

	// '@@API_TOKEN@@' is replaced from the AER_API_TOKEN environment variable
	// (a `replaceWithEnv` replacement). It stays blank when the variable is
	// unset because `allowUnsetEnvVariable` is true.
	public static String apiToken() {
		return '@@API_TOKEN@@';
	}
}
