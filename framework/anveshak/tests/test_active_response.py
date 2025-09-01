#!/usr/bin/env python
# Copyright (C) 2015, Anveshak Inc.
# Created by C3ihub <www.c3ihub.com>.
# This program is free software; you can redistribute it and/or modify it under the terms of GPLv2

import os
import sys
from unittest.mock import patch, MagicMock

import pytest

with patch('anveshak.core.common.anveshak_uid'):
    with patch('anveshak.core.common.anveshak_gid'):
        sys.modules['anveshak.rbac.orm'] = MagicMock()
        import anveshak.rbac.decorators
        from anveshak.tests.util import RBAC_bypasser

        del sys.modules['anveshak.rbac.orm']
        anveshak.rbac.decorators.expose_resources = RBAC_bypasser

        from anveshak.active_response import run_command
        from anveshak.core.tests.test_active_response import agent_config, agent_info_exception_and_version

test_data_path = os.path.join(os.path.dirname(os.path.realpath(__file__)), 'data', 'etc', 'shared', 'ar.conf')
full_agent_list = ['000', '001', '002', '003', '004', '005', '006', '007', '008']


# Tests

@pytest.mark.parametrize('message_exception, send_exception, agent_id, command, arguments, alert, version', [
    (1701, None, ['999'], 'restart-anveshak0', [], None, 'Anveshak v4.0.0'),
    (1703, None, ['000'], 'restart-anveshak0', [], None, 'Anveshak v4.0.0'),
    (1650, None, ['001'], None, [], None, 'Anveshak v4.0.0'),
    (1652, None, ['002'], 'random', [], None, 'Anveshak v4.0.0'),
    (None, 1707, ['003'], 'restart-anveshak0', [], None, None),
    (None, 1750, ['004'], 'restart-anveshak0', [], None, 'Anveshak v4.0.0'),
    (None, None, ['005'], 'restart-anveshak0', [], None, 'Anveshak v4.0.0'),
    (None, None, ['006'], '!custom-ar', [], None, 'Anveshak v4.0.0'),
    (None, None, ['007'], 'restart-anveshak0', ["arg1", "arg2"], None, 'Anveshak v4.0.0'),
    (None, None, ['001', '002', '003', '004', '005', '006'], 'restart-anveshak0', [], None, 'Anveshak v4.0.0'),
    (None, None, ['001'], 'restart-anveshak0', ["arg1", "arg2"], None, 'Anveshak v4.2.0'),
    (None, None, ['002'], 'restart-anveshak0', [], None, 'Anveshak v4.2.1'),
])
@patch("anveshak.core.anveshak_queue.AnveshakQueue._connect")
@patch("anveshak.syscheck.AnveshakQueue._send", return_value='1')
@patch("anveshak.core.anveshak_queue.AnveshakQueue.close")
@patch('anveshak.core.common.AR_CONF', new=test_data_path)
@patch('anveshak.active_response.get_agents_info', return_value=full_agent_list)
def test_run_command(mock_get_agents_info, mock_close, mock_send, mock_conn, message_exception,
                     send_exception, agent_id, command, arguments, alert, version):
    """Verify the proper operation of active_response module.

    Parameters
    ----------
    message_exception : int
        Exception code expected when calling create_message.
    send_exception : int
        Exception code expected when calling send_command.
    agent_id : list
        Agents on which to execute the Active response command.
    command : string
        Command to be executed on the agent.
    arguments : list
        Arguments of the command.
    custom : boolean
        True if command is a script.
    version : list
        List with the agent version to test whether the message sent was the correct one or not.
    """
    with patch('anveshak.core.agent.Agent.get_basic_information',
               return_value=agent_info_exception_and_version(send_exception, version)):
        with patch('anveshak.core.agent.Agent.get_config', return_value=agent_config(send_exception)):
            if message_exception:
                ret = run_command(agent_list=agent_id, command=command, arguments=arguments, alert=alert)
                assert ret.render()['data']['failed_items'][0]['error']['code'] == message_exception
            else:
                ret = run_command(agent_list=agent_id, command=command, arguments=arguments, alert=alert)
                if send_exception:
                    assert ret.render()['message'] == 'AR command was not sent to any agent'
                    assert ret.render()['data']['failed_items'][0]['error']['code'] == send_exception
                else:
                    assert ret.render()['message'] == 'AR command was sent to all agents'
