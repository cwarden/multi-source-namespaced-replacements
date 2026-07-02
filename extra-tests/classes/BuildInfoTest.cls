@IsTest
private class BuildInfoTest {
	// Lives in the `extra-tests` package directory but exercises BuildInfo from
	// the `force-app` package directory — verifying multiple source directories
	// are loaded together.
	@IsTest
	static void build_label_is_replaced_from_file() {
		System.assertEquals('v1.2.3', BuildInfo.label(), 'build label should be staged from config/build-label.txt');
	}

	@IsTest
	static void api_token_is_blank_when_env_unset() {
		System.assertEquals('', BuildInfo.apiToken(), 'api token should be blank when AER_API_TOKEN is unset');
	}
}
