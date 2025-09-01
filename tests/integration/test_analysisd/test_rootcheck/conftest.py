# Copyright (C) 2015-2024, Anveshak Inc.
# Created by C3ihub <www.c3ihub.com>.
# This program is free software; you can redistribute it and/or modify it under the terms of GPLv2

import pytest

from anveshak_testing.constants.paths.logs import ANVESHAK_LOG_PATH
from anveshak_testing.modules.modulesd import patterns
from anveshak_testing.tools.monitors.file_monitor import FileMonitor
from anveshak_testing.utils import callbacks
from anveshak_testing.utils.manage_agents import remove_agents
from anveshak_testing.utils.services import control_service
from anveshak_testing.tools.simulators.agent_simulator import create_agents


@pytest.fixture()
def wait_for_rootcheck_start():
    # Wait for module rootcheck starts
    anveshak_log_monitor = FileMonitor(ANVESHAK_LOG_PATH)
    anveshak_log_monitor.start(callback=callbacks.generate_callback(patterns.MODULESD_STARTED, {
                              'integration': 'rootcheck'
                          }))
    assert (anveshak_log_monitor.callback_result == None), f'Error invalid configuration event not detected'


@pytest.fixture()
def simulate_agents(request):
    agents = []
    for _ in range(request.getfixturevalue("test_metadata")["agents_number"]):
       agent = create_agents(1, 'localhost')[0]

    yield agents
    # Delete simulated agents
    control_service('start')
    for agent in agents:
        remove_agents(agent.id,'manage_agents')
    control_service('stop')
