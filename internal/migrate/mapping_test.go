package migrate

import "testing"

func TestDetectMajor(t *testing.T) {
	const withRequiredVersion = `terraform {
  required_version = ">= 1.5.0"
  required_providers {
    netbox = {
      source  = "e-breuninger/netbox"
      version = "6.0.1"
    }
  }
}
`
	const versionBeforeSource = `terraform {
  required_version = ">= 1.5.0"
  required_providers {
    netbox = {
      version = "~> 6.0"
      source  = "registry.terraform.io/e-breuninger/netbox"
    }
  }
}
`
	const openTofuSource = `terraform {
  required_version = ">= 1.6.0"
  required_providers {
    netbox = {
      source  = "registry.opentofu.org/e-breuninger/netbox"
      version = ">= 6.0.1"
    }
  }
}
`
	const requiredVersionOnly = `terraform {
  required_version = ">= 1.5.0"
  required_providers {
    netbox = {
      source = "e-breuninger/netbox"
    }
  }
}
`
	cases := []struct {
		name  string
		files map[string][]byte
		major int
		where string
	}{
		{
			name:  "provider version, not terraform's required_version",
			files: map[string][]byte{"versions.tf": []byte(withRequiredVersion)},
			major: 6, where: "versions.tf",
		},
		{
			name:  "version written before source",
			files: map[string][]byte{"versions.tf": []byte(versionBeforeSource)},
			major: 6, where: "versions.tf",
		},
		{
			name:  "opentofu registry address",
			files: map[string][]byte{"versions.tf": []byte(openTofuSource)},
			major: 6, where: "versions.tf",
		},
		{
			name:  "required_version alone is not a provider constraint",
			files: map[string][]byte{"versions.tf": []byte(requiredVersionOnly)},
			major: 0, where: "",
		},
		{
			name: "highest major, and the earliest file that names it",
			files: map[string][]byte{
				"b/versions.tf": []byte("source = \"e-breuninger/netbox\"\nversion = \"~> 6.0\"\n"),
				"a/versions.tf": []byte("source = \"e-breuninger/netbox\"\nversion = \"~> 6.0\"\n"),
				"c/versions.tf": []byte("source = \"e-breuninger/netbox\"\nversion = \"~> 5.0\"\n"),
			},
			major: 6, where: "a/versions.tf",
		},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			major, where := DetectMajor(tc.files)
			if major != tc.major || where != tc.where {
				t.Errorf("DetectMajor() = %d, %q; want %d, %q", major, where, tc.major, tc.where)
			}
		})
	}
}
