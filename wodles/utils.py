# Copyright (C) 2015, Anveshak Inc.
# Created by C3ihub <www.c3ihub.com>.
# This program is free software; you can redistribute it and/or modify it under the terms of GPLv2

import os
import subprocess
from functools import lru_cache
from sys import exit


@lru_cache(maxsize=None)
def find_anveshak_path() -> str:
    """
    Get the Anveshak installation path.

    Returns
    -------
    str
        Path where Anveshak is installed or empty string if there is no framework in the environment.
    """
    abs_path = os.path.abspath(os.path.dirname(__file__))
    allparts = []
    while 1:
        parts = os.path.split(abs_path)
        if parts[0] == abs_path:  # sentinel for absolute paths
            allparts.insert(0, parts[0])
            break
        elif parts[1] == abs_path:  # sentinel for relative paths
            allparts.insert(0, parts[1])
            break
        else:
            abs_path = parts[0]
            allparts.insert(0, parts[1])

    anveshak_path = ''
    try:
        for i in range(0, allparts.index('wodles')):
            anveshak_path = os.path.join(anveshak_path, allparts[i])
    except ValueError:
        pass

    return anveshak_path


def call_anveshak_control(option: str) -> str:
    """
    Execute the anveshak-control script with the parameters specified.

    Parameters
    ----------
    option : str
        The option that will be passed to the script.

    Returns
    -------
    str
        The output of the call to anveshak-control.
    """
    anveshak_control = os.path.join(find_anveshak_path(), "bin", "anveshak-control")
    try:
        proc = subprocess.Popen([anveshak_control, option], stdout=subprocess.PIPE)
        (stdout, stderr) = proc.communicate()
        return stdout.decode()
    except (OSError, ChildProcessError):
        print(f'ERROR: a problem occurred while executing {anveshak_control}')
        exit(1)


def get_anveshak_info(field: str) -> str:
    """
    Execute the anveshak-control script with the 'info' argument, filtering by field if specified.

    Parameters
    ----------
    field : str
        The field of the output that's being requested. Its value can be 'ANVESHAK_VERSION', 'ANVESHAK_REVISION' or
        'ANVESHAK_TYPE'.

    Returns
    -------
    str
        The output of the anveshak-control script.
    """
    anveshak_info = call_anveshak_control("info")
    if not anveshak_info:
        return "ERROR"

    if not field:
        return anveshak_info

    env_variables = anveshak_info.rsplit("\n")
    env_variables.remove("")
    anveshak_env_vars = dict()
    for env_variable in env_variables:
        key, value = env_variable.split("=")
        anveshak_env_vars[key] = value.replace("\"", "")

    return anveshak_env_vars[field]


@lru_cache(maxsize=None)
def get_anveshak_version() -> str:
    """
    Return the version of Anveshak installed.

    Returns
    -------
    str
        The version of Anveshak installed.
    """
    return get_anveshak_info("ANVESHAK_VERSION")


@lru_cache(maxsize=None)
def get_anveshak_revision() -> str:
    """
    Return the revision of the Anveshak instance installed.

    Returns
    -------
    str
        The revision of the Anveshak instance installed.
    """
    return get_anveshak_info("ANVESHAK_REVISION")


@lru_cache(maxsize=None)
def get_anveshak_type() -> str:
    """
    Return the type of Anveshak instance installed.

    Returns
    -------
    str
        The type of Anveshak instance installed.
    """
    return get_anveshak_info("ANVESHAK_TYPE")


ANALYSISD = os.path.join(find_anveshak_path(), 'queue', 'sockets', 'queue')
# Max size of the event that ANALYSISID can handle
MAX_EVENT_SIZE = 65535
