'''
copyright: Copyright (C) 2015-2024, Anveshak Inc.

           Created by C3ihub <www.c3ihub.com>.

           This program is free software; you can redistribute it and/or modify it under the terms of GPLv2

type: integration

brief: The 'anveshak-analysisd' daemon receives the log messages and compares them to the rules.
       It then creates an alert when a log message matches an applicable rule.
       Specifically, these tests will check if the 'anveshak-analysisd' daemon correctly handles
       incoming events related to file integrity.

components:
    - analysisd

suite: integrity_messages

targets:
    - manager

daemons:
    - anveshak-analysisd
    - anveshak-db

os_platform:
    - linux

os_version:
    - Arch Linux
    - Amazon Linux 2
    - Amazon Linux 1
    - CentOS 8
    - CentOS 7
    - Debian Buster
    - Red Hat 8
    - Ubuntu Focal
    - Ubuntu Bionic

references:
    - https://documentation.c3ihub.hids.com/current/user-manual/reference/daemons/anveshak-analysisd.html

tags:
    - events
    - fim
'''
import pytest

from pathlib import Path

from anveshak_testing import session_parameters
from anveshak_testing.constants.daemons import ANVESHAK_DB_DAEMON, ANALYSISD_DAEMON
from anveshak_testing.constants.paths.sockets import ANVESHAK_DB_SOCKET_PATH, ANALYSISD_QUEUE_SOCKET_PATH
from anveshak_testing.modules.analysisd import patterns, configuration as analysisd_config
from anveshak_testing.modules.monitord import configuration as monitord_config
from anveshak_testing.tools import mitm
from anveshak_testing.utils import configuration, callbacks

from . import TEST_CASES_PATH

pytestmark = [pytest.mark.server, pytest.mark.tier(level=0)]

# Configuration and cases data.
test_cases_path = Path(TEST_CASES_PATH, 'cases_integrity_messages.yaml')

# Test configurations.
_, test_metadata, test_cases_ids = configuration.get_test_cases_data(test_cases_path)

# Test internal options.
local_internal_options = {analysisd_config.ANALYSISD_DEBUG: '2', monitord_config.MONITORD_ROTATE_LOG: '0'}

# Test variables.
receiver_sockets_params = [(ANALYSISD_QUEUE_SOCKET_PATH, 'AF_UNIX', 'UDP')]

mitm_wdb = mitm.ManInTheMiddle(address=ANVESHAK_DB_SOCKET_PATH, family='AF_UNIX', connection_protocol='TCP')
mitm_analysisd = mitm.ManInTheMiddle(address=ANALYSISD_QUEUE_SOCKET_PATH, family='AF_UNIX', connection_protocol='UDP')
monitored_sockets_params = [(ANVESHAK_DB_DAEMON, mitm_wdb, True), (ANALYSISD_DAEMON, mitm_analysisd, True)]

receiver_sockets, monitored_sockets = None, None  # Set in the fixtures


# Test function.
@pytest.mark.parametrize('test_metadata', test_metadata, ids=test_cases_ids)
def test_integrity_messages(test_metadata, configure_local_internal_options, configure_sockets_environment_module,
                       connect_to_sockets_module, wait_for_analysisd_startup):
    '''
    description: Check if when the 'anveshak-analysisd' daemon socket receives a message with
                 a file integrity-related event, it generates the corresponding alert that
                 sends to the 'anveshak-db' daemon socket.
                 The 'validate_analysis_integrity_state' function checks if an 'analysisd'
                 integrity message is properly formatted.

    anveshak_min_version: 4.2.0

    tier: 0

    parameters:
        - test_metadata:
            type: dict
            brief: Test case metadata.
        - configure_local_internal_options:
            type: fixture
            brief: Configure the Anveshak local internal options.
        - configure_sockets_environment_module:
            type: fixture
            brief: Configure environment for sockets and MITM.
        - connect_to_sockets_module:
            type: fixture
            brief: Connect to a given list of sockets.
        - wait_for_analysisd_startup:
            type: fixture
            brief: Wait until the 'anveshak-analysisd' has begun and the 'alerts.json' file is created.

    assertions:
        - Verify that the integrity messages generated are consistent with the events received.

    input_description: Different test cases that are contained in an external YAML file (integrity_messages.yaml)
                       that includes 'syscheck' events data and the expected output.

    expected_output:
        - Multiple messages (integrity logs) corresponding to each test case,
          located in the external input data file.

    tags:
        - alerts
        - man_in_the_middle
        - wdb_socket
    '''
    callback = callbacks.generate_callback(patterns.ANALYSISD_QUEUE_DB_MESSSAGE)

    # Start monitor
    receiver_sockets[0].send(test_metadata['input'])
    monitored_sockets[0].start(callback=callback, timeout=3*session_parameters.default_timeout)

    # Check that expected message appears
    expected = callback(test_metadata['output'])
    assert monitored_sockets[0].callback_result == expected, 'Failed test case stage: {}'.format(test_metadata['stage'])
