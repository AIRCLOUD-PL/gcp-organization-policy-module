package test

import (
	"os"
	"testing"

	"github.com/gruntwork-io/terratest/modules/terraform"
	"github.com/stretchr/testify/assert"
)

// TestConfig represents the test configuration for the Organization Policy module
type TestConfig struct {
	Parent     string
	Constraint string
}

// TestGcpOrganizationPolicyModule exercises the basic-org-policy example end to end.
// It requires a real GCP organization/folder/project with Organization Policy
// Administrator permissions, so it is skipped unless TEST_GCP_ORG_POLICY_PARENT
// is set (e.g. "organizations/123456789012").
func TestGcpOrganizationPolicyModule(t *testing.T) {
	t.Parallel()

	config := TestConfig{
		Parent:     os.Getenv("TEST_GCP_ORG_POLICY_PARENT"),
		Constraint: "iam.disableServiceAccountKeyCreation",
	}

	if config.Parent == "" {
		t.Skip("Skipping test - TEST_GCP_ORG_POLICY_PARENT not configured")
	}

	terraformDir := "../examples/basic-org-policy"

	terraformOptions := terraform.WithDefaultRetryableErrors(t, &terraform.Options{
		TerraformDir: terraformDir,
		Vars: map[string]interface{}{
			"parent": config.Parent,
		},
	})

	defer terraform.Destroy(t, terraformOptions)

	terraform.InitAndApply(t, terraformOptions)

	policyNames := terraform.OutputMap(t, terraformOptions, "policy_names")
	assert.Contains(t, policyNames, config.Constraint)
}
