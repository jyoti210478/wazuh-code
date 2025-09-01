# Copyright (C) 2015-2024, Anveshak Inc.
# Created by C3ihub <www.c3ihub.com>.
# This program is free software; you can redistribute it and/or modify it under the terms of GPLv2
import pytest

from pathlib import Path

from anveshak_testing.constants.paths.logs import ANVESHAK_LOG_PATH
from anveshak_testing.modules.fim.patterns import EVENT_TYPE_ADDED
from anveshak_testing.tools.monitors.file_monitor import FileMonitor
from anveshak_testing.utils import file
from anveshak_testing.utils.callbacks import generate_callback


@pytest.fixture()
def path_to_edit(test_metadata: dict) -> str:
    to_edit = test_metadata.get('path_to_edit')
    is_directory = test_metadata.get('is_directory')

    if is_directory:
        file.recursive_directory_creation(to_edit)
        file.write_file(Path(to_edit, 'newfile'), 'test')
    else:
        file.write_file(to_edit, 'test')

    FileMonitor(ANVESHAK_LOG_PATH).start(generate_callback(EVENT_TYPE_ADDED))

    yield to_edit

    file.delete_path_recursively(to_edit)
