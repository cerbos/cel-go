package main

import (
	"fmt"
	"unsafe"

	"github.com/google/cel-go/cel"
)

//go:wasmexport x
func X() uint64 {
	buffer := x()
	return (uint64(uintptr(unsafe.Pointer(&buffer[0]))) << 32) | uint64(uint32(len(buffer)))
}

func x() []byte {
	env, err := cel.NewEnv()
	if err != nil {
		return []byte(err.Error())
	}

	ast, issues := env.Compile("1 + 1")
	if issues.Err() != nil {
		return []byte(issues.String())
	}

	program, err := env.Program(ast)
	if err != nil {
		return []byte(err.Error())
	}

	result, _, err := program.Eval(map[string]any{})
	if err != nil {
		return []byte(err.Error())
	}

	return fmt.Appendf(nil, "%v", result.Value())
}
