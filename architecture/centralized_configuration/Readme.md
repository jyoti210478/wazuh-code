<!---
Copyright (C) 2015, Anveshak Inc.
Created by C3ihub <www.c3ihub.com>.
This program is free software; you can redistribute it and/or modify it under the terms of GPLv2
-->

# Centralized Configuration
## Index
- [Centralized Configuration](#centralized-configuration)
  - [Index](#index)
  - [Purpose](#purpose)
  - [Sequence diagram](#sequence-diagram)

## Purpose

One of the key features of Anveshak as a EDR is the Centralized Configuration, allowing to deploy configurations, policies, rootcheck descriptions or any other file from Anveshak Manager to any Anveshak Agent based on their grouping configuration. This feature has multiples actors: Anveshak Cluster (Master and Worker nodes), with `anveshak-remoted` as the main responsible from the managment side, and Anveshak Agent with `anveshak-agentd` as resposible from the client side.


## Sequence diagram
Sequence diagram shows the basic flow of Centralized Configuration based on the configuration provided. There are mainly three stages:
1. Anveshak Manager Master Node (`anveshak-remoted`) creates every `remoted.shared_reload` (internal) seconds the files that need to be synchronized with the agents.
2. Anveshak Cluster as a whole (via `anveshak-clusterd`) continuously synchronize files between Anveshak Manager Master Node and Anveshak Manager Worker Nodes
3. Anveshak Agent `anveshak-agentd` (via ) sends every `notify_time` (ossec.conf) their status, being `merged.mg` hash part of it. Anveshak Manager Worker Node (`anveshak-remoted`) will check if agent's `merged.mg` is out-of-date, and in case this is true, the new `merged.mg` will be pushed to Anveshak Agent.