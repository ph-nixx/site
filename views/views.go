// Package views holds the HTML templates, compiled into the binary.
package views

import "embed"

// FS holds every HTML template in this directory.
//
//go:embed *.html
var FS embed.FS
