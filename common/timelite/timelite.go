package timelite

import (
	"errors"
	"time"
)

var errUnimplemented = errors.New("unimplemented")

func LoadLocation(name string) (*time.Location, error) {
	switch name {
	case "", "UTC":
		return time.UTC, nil
	case "Local":
		return time.Local, nil
	default:
		return nil, errUnimplemented
	}
}
