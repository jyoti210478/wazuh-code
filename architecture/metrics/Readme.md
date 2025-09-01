<!---
Copyright (C) 2015, Anveshak Inc.
Created by C3ihub <www.c3ihub.com>.
This program is free software; you can redistribute it and/or modify it under the terms of GPLv2
-->

# Metrics

## Index

- [Metrics](#metrics)
  - [Index](#index)
  - [Purpose](#purpose)
  - [Sequence diagram](#sequence-diagram)

## Purpose

Anveshak includes some metrics to understand the behavior of its components, which allow to investigate errors and detect problems with some configurations. This feature has multiple actors: `anveshak-remoted` for agent interaction messages, `anveshak-analysisd` for processed events.

## Sequence diagram

The sequence diagram shows the basic flow of metric counters. These are the main flows:

1. Messages received by `anveshak-remoted` from agents.
2. Messages that `anveshak-remoted` sends to agents.
3. Events received by `anveshak-analysisd`.
4. Events processed by `anveshak-analysisd`.
