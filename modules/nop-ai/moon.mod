// MoonBit module manifest for nop-ai.

name = "entropy-cloud/nop-ai"

version = "0.1.0"

readme = "README.mbt.md"

repository = ""

license = "MIT"

keywords = [ "nop", "ai", "gateway", "failover" ]

description = "AI gateway failover pure logic (error classification / circuit breaker / candidate selection / stream switch window / metrics projection) plus the tool/MCP/RAG/agent-plan struct contract face for the nop platform port."

preferred_target = "wasm"

source = "src"

import {
  "entropy-cloud/nop-core@0.1.0",
}
