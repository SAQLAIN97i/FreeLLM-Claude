# MausBot integration — planned

This directory is a design boundary only. No live adapter, task queue, Telegram bridge, or agent-to-agent execution is included yet.

Before implementation: define a narrow authenticated task API; validate inputs; isolate workspaces; require explicit approval for destructive shell/file/network actions; enforce timeouts, output limits, cancellation and rate limits; redact secrets from logs; and test against a running MausBot instance.
