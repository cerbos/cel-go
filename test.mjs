import "./tinygo.js";
// import "/opt/homebrew/Cellar/go/1.26.0/libexec/lib/wasm/wasm_exec.js";
import { readFile } from "fs/promises";

const go = new Go();
const source = await readFile("./server.wasm");
const { instance } = await WebAssembly.instantiate(source, go.importObject);
go.run(instance);

const pointer = instance.exports.x();
const bytes = new Uint8Array(instance.exports.mem.buffer, Number(pointer >> 32n), Number(pointer & 0xffffffffn));

console.log(new TextDecoder().decode(bytes))
