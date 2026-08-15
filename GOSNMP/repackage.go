package main

import (
	"archive/tar"
	"crypto/sha256"
	"encoding/hex"
	"fmt"
	"io"
	"os"
)

func main() {
	binaryPath := `d:\GOSNMP\snmp-olt-zte-binary`
	outputTar := `d:\GOSNMP\snmp-olt-zte-image.tar`

	binData, err := os.ReadFile(binaryPath)
	if err != nil {
		fmt.Printf("Error reading binary: %v\n", err)
		os.Exit(1)
	}

	layerFile, err := os.Create(`d:\GOSNMP\layer.tar`)
	if err != nil {
		fmt.Printf("Error creating layer.tar: %v\n", err)
		os.Exit(1)
	}
	hasher := sha256.New()
	layerMw := io.MultiWriter(layerFile, hasher)
	tw := tar.NewWriter(layerMw)

	err = tw.WriteHeader(&tar.Header{
		Name:     "app/",
		Mode:     0755,
		Typeflag: tar.TypeDir,
	})
	if err != nil {
		fmt.Printf("Error header app: %v\n", err)
		os.Exit(1)
	}

	err = tw.WriteHeader(&tar.Header{
		Name:     "app/snmp-olt-zte",
		Mode:     0755,
		Size:     int64(len(binData)),
		Typeflag: tar.TypeReg,
	})
	if err != nil {
		fmt.Printf("Error header bin: %v\n", err)
		os.Exit(1)
	}

	tw.Write(binData)
	tw.Close()
	layerFile.Close()

	layerSha := hex.EncodeToString(hasher.Sum(nil))

	configJson := fmt.Sprintf(`{
  "architecture": "amd64",
  "config": {
    "Entrypoint": ["/app/snmp-olt-zte"],
    "WorkingDir": "/app",
    "ExposedPorts": { "8081/tcp": {} }
  },
  "created": "2026-08-07T15:00:00Z",
  "os": "linux",
  "rootfs": {
    "type": "layers",
    "diff_ids": ["sha256:%s"]
  }
}`, layerSha)

	os.WriteFile(`d:\GOSNMP\config.json`, []byte(configJson), 0644)

	manifestJson := `[
  {
    "Config": "config.json",
    "RepoTags": ["snmp-olt-zte:latest"],
    "Layers": ["layer.tar"]
  }
]`
	os.WriteFile(`d:\GOSNMP\manifest.json`, []byte(manifestJson), 0644)

	finalTar, err := os.Create(outputTar)
	if err != nil {
		fmt.Printf("Error creating final tar: %v\n", err)
		os.Exit(1)
	}
	defer finalTar.Close()
	twFinal := tar.NewWriter(finalTar)

	addFileToTar := func(name string, filePath string) {
		data, _ := os.ReadFile(filePath)
		twFinal.WriteHeader(&tar.Header{
			Name:     name,
			Mode:     0644,
			Size:     int64(len(data)),
			Typeflag: tar.TypeReg,
		})
		twFinal.Write(data)
	}

	addFileToTar("manifest.json", `d:\GOSNMP\manifest.json`)
	addFileToTar("config.json", `d:\GOSNMP\config.json`)
	addFileToTar("layer.tar", `d:\GOSNMP\layer.tar`)
	twFinal.Close()

	fmt.Println("SUCCESS_REPACKAGED_0755_EXECUTABLE")
}
