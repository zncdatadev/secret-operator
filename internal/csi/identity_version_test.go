package csi

import (
	"testing"

	"github.com/container-storage-interface/spec/lib/go/csi"
)

func TestIdentityVersion(t *testing.T) {
	for _, v := range []string{"0.0.0-dev", "0.5.0-dev", "0.5.0"} {
		info, err := NewIdentityServer(DefaultDriverName, v).GetPluginInfo(t.Context(), &csi.GetPluginInfoRequest{})
		if err != nil {
			t.Fatal(err)
		}
		if info.Name != DefaultDriverName || info.VendorVersion != v {
			t.Fatalf("unexpected identity for %s: %v", v, info)
		}
	}
}
