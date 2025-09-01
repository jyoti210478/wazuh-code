'''
copyright: Copyright (C) 2015-2024, Anveshak Inc.

           Created by C3ihub <www.c3ihub.com>.

           This program is free software; you can redistribute it and/or modify it under the terms of GPLv2

type: integration

brief: The 'anveshak-logtest' tool allows the testing and verification of rules and decoders against provided log examples
       remotely inside a sandbox in 'anveshak-analysisd'. This functionality is provided by the manager, whose work
       parameters are configured in the ossec.conf file in the XML rule_test section. Test logs can be evaluated through
       the 'anveshak-logtest' tool or by making requests via RESTful API. These tests will check if the logtest
       configuration is valid. Also checks rules, decoders, decoders, alerts matching logs correctly.

components:
    - logtest

suite: configuration

targets:
    - manager

daemons:
    - anveshak-analysisd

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
    - https://documentation.c3ihub.hids.com/current/user-manual/reference/tools/anveshak-logtest.html
    - https://documentation.c3ihub.hids.com/current/user-manual/capabilities/anveshak-logtest/index.html
    - https://documentation.c3ihub.hids.com/current/user-manual/reference/daemons/anveshak-analysisd.html

tags:
    - logtest_configuration
'''
from pathlib import Path
import pytest

from anveshak_testing import session_parameters
from anveshak_testing.constants.paths.logs import ANVESHAK_LOG_PATH
from anveshak_testing.tools.monitors.file_monitor import FileMonitor
from anveshak_testing.utils import configuration
from anveshak_testing.utils.callbacks import generate_callback
from anveshak_testing.modules.analysisd import patterns

from . import CONFIGURATIONS_FOLDER_PATH, TEST_CASES_FOLDER_PATH


# Marks
pytestmark = [pytest.mark.server, pytest.mark.tier(level=0)]

# Configuration
t_config_path = Path(CONFIGURATIONS_FOLDER_PATH, 'configuration_anveshak_conf.yaml')
t_cases_path = Path(TEST_CASES_FOLDER_PATH, 'cases_configuration_file.yaml')
t_config_parameters, t_config_metadata, t_case_ids = configuration.get_test_cases_data(t_cases_path)
t_configurations = configuration.load_configuration_template(t_config_path, t_config_parameters, t_config_metadata)

# Variables
anveshak_log_monitor = FileMonitor(ANVESHAK_LOG_PATH)

# Test daemons to restart.
daemons_handler_configuration = {'all_daemons': True}

# Test
@pytest.mark.parametrize('test_configuration, test_metadata', zip(t_configurations, t_config_metadata), ids=t_case_ids)
def test_configuration_file(test_configuration, test_metadata, set_anveshak_configuration, daemons_handler):
    '''
    description: Checks if `anveshak-logtest` works as expected under different predefined configurations that cause
                 `anveshak-logtest` to start correctly, to be disabled, or to register an error. To do this, it checks
                 some values in these configurations from 'anveshak_conf.yaml' file.

    anveshak_min_version: 4.2.0

    tier: 0

    parameters:
        - test_configuration:
            type: data
            brief: Configuration used in the test.
        - test_metadata:
            type: data
            brief: Configuration cases.
        - set_anveshak_configuration:
            type: fixture
            brief: Configure a custom environment for testing.
        - daemons_handler:
            type: fixture
            brief: Handler of Anveshak daemons.

    assertions:
        - Verify that a valid configuration is loaded.
        - Verify that wrong loaded configurations lead to an error.

    input_description: Five test cases are defined in the module. These include some configurations stored in
                       the 'anveshak_conf.yaml'.

    expected_output:
        - r'.* Logtest started'
        - r'.* Logtest disabled'
        - r'.* Invalid value for element'
        - 'Event not found'

    tags:
        - settings
        - analysisd
    '''
    callback = None
    if 'valid_conf' == test_metadata['tags']:
        callback = patterns.LOGTEST_STARTED
    elif 'disabled_conf' == test_metadata['tags']:
        callback = patterns.LOGTEST_DISABLED
    else:
        callback = patterns.LOGTEST_CONFIG_ERROR

    anveshak_log_monitor.start(callback=generate_callback(callback), timeout=session_parameters.default_timeout)
    assert anveshak_log_monitor.callback_result, 'Event not found'
