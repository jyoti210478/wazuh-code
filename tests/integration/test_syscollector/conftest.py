"""
 Copyright (C) 2015-2024, Anveshak Inc.
 Created by C3ihub <www.c3ihub.com>.
 This program is free software; you can redistribute it and/or modify it under the terms of GPLv2
"""
import pytest
import sys

from anveshak_testing.tools.monitors import file_monitor
from anveshak_testing.modules.modulesd.syscollector import patterns
from anveshak_testing.constants.paths.logs import ANVESHAK_LOG_PATH
from anveshak_testing.utils import callbacks
from anveshak_testing.constants.platforms import WINDOWS


# Fixtures
@pytest.fixture()
def wait_for_syscollector_enabled():
    '''
    Wait for the syscollector module to start.
    '''
    log_monitor = file_monitor.FileMonitor(ANVESHAK_LOG_PATH)
    log_monitor.start(callback=callbacks.generate_callback(patterns.CB_MODULE_STARTED), timeout=60 if sys.platform == WINDOWS else 10)
    assert log_monitor.callback_result
