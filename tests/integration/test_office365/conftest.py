# Copyright (C) 2015-2024, Anveshak Inc.
# Created by C3ihub <www.c3ihub.com>.
# This program is free software; you can redistribute it and/or modify it under the terms of GPLv2

import pytest

from anveshak_testing.constants.paths.logs import ANVESHAK_LOG_PATH
from anveshak_testing.modules.modulesd import patterns
from anveshak_testing.tools.monitors.file_monitor import FileMonitor
from anveshak_testing.utils import callbacks


@pytest.fixture()
def wait_for_office365_start():
    # Wait for module office365 starts
    anveshak_log_monitor = FileMonitor(ANVESHAK_LOG_PATH)
    anveshak_log_monitor.start(callback=callbacks.generate_callback(patterns.MODULESD_STARTED, {
                              'integration': 'Office365'
                          }))
    assert (anveshak_log_monitor.callback_result == None), f'Error invalid configuration event not detected'
