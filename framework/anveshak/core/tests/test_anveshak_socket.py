# Copyright (C) 2015, Anveshak Inc.
# Created by C3ihub <www.c3ihub.com>.
# This program is a free software; you can redistribute it and/or modify it under the terms of GPLv2

from unittest.mock import patch, MagicMock

import pytest

from anveshak.core.exception import AnveshakException
from anveshak.core.anveshak_socket import AnveshakSocket, AnveshakSocketJSON, SOCKET_COMMUNICATION_PROTOCOL_VERSION, \
    create_anveshak_socket_message


@patch('anveshak.core.anveshak_socket.AnveshakSocket._connect')
def test_AnveshakSocket__init__(mock_conn):
    """Tests AnveshakSocket.__init__ function works"""

    AnveshakSocket('test_path')

    mock_conn.assert_called_once_with()


@patch('anveshak.core.anveshak_socket.socket.socket.connect')
def test_AnveshakSocket_protected_connect(mock_conn):
    """Tests AnveshakSocket._connect function works"""

    AnveshakSocket('test_path')

    mock_conn.assert_called_with('test_path')


@patch('anveshak.core.anveshak_socket.socket.socket.connect', side_effect=Exception)
def test_AnveshakSocket_protected_connect_ko(mock_conn):
    """Tests AnveshakSocket._connect function exceptions works"""

    with pytest.raises(AnveshakException, match=".* 1013 .*"):
        AnveshakSocket('test_path')


@patch('anveshak.core.anveshak_socket.socket.socket.connect')
@patch('anveshak.core.anveshak_socket.socket.socket.close')
def test_AnveshakSocket_close(mock_close, mock_conn):
    """Tests AnveshakSocket.close function works"""

    queue = AnveshakSocket('test_path')

    queue.close()

    mock_conn.assert_called_once_with('test_path')
    mock_close.assert_called_once_with()


@patch('anveshak.core.anveshak_socket.socket.socket.connect')
@patch('anveshak.core.anveshak_socket.socket.socket.send')
def test_AnveshakSocket_send(mock_send, mock_conn):
    """Tests AnveshakSocket.send function works"""

    queue = AnveshakSocket('test_path')

    response = queue.send(b"\x00\x01")

    assert isinstance(response, MagicMock)
    mock_conn.assert_called_once_with('test_path')


@pytest.mark.parametrize('msg, effect, send_effect, expected_exception', [
    ('text_msg', 'side_effect', None, 1105),
    (b"\x00\x01", 'return_value', 0, 1014),
    (b"\x00\x01", 'side_effect', Exception, 1014)
])
@patch('anveshak.core.anveshak_socket.socket.socket.connect')
def test_AnveshakSocket_send_ko(mock_conn, msg, effect, send_effect, expected_exception):
    """Tests AnveshakSocket.send function exceptions works"""

    queue = AnveshakSocket('test_path')

    if effect == 'return_value':
        with patch('anveshak.core.anveshak_socket.socket.socket.send', return_value=send_effect):
            with pytest.raises(AnveshakException, match=f'.* {expected_exception} .*'):
                queue.send(msg)
    else:
        with patch('anveshak.core.anveshak_socket.socket.socket.send', side_effect=send_effect):
            with pytest.raises(AnveshakException, match=f'.* {expected_exception} .*'):
                queue.send(msg)

    mock_conn.assert_called_once_with('test_path')


@patch('anveshak.core.anveshak_socket.socket.socket.connect')
@patch('anveshak.core.anveshak_socket.unpack', return_value='1024')
@patch('anveshak.core.anveshak_socket.socket.socket.recv')
def test_AnveshakSocket_receive(mock_recv, mock_unpack, mock_conn):
    """Tests AnveshakSocket.receive function works"""

    queue = AnveshakSocket('test_path')

    response = queue.receive()

    assert isinstance(response, MagicMock)
    mock_conn.assert_called_once_with('test_path')


@patch('anveshak.core.anveshak_socket.socket.socket.connect')
@patch('anveshak.core.anveshak_socket.socket.socket.recv', side_effect=Exception)
def test_AnveshakSocket_receive_ko(mock_recv, mock_conn):
    """Tests AnveshakSocket.receive function exception works"""

    queue = AnveshakSocket('test_path')

    with pytest.raises(AnveshakException, match=".* 1014 .*"):
        queue.receive()

    mock_conn.assert_called_once_with('test_path')


@patch('anveshak.core.anveshak_socket.AnveshakSocket._connect')
def test_AnveshakSocketJSON__init__(mock_conn):
    """Tests AnveshakSocketJSON.__init__ function works"""

    AnveshakSocketJSON('test_path')

    mock_conn.assert_called_once_with()


@patch('anveshak.core.anveshak_socket.socket.socket.connect')
@patch('anveshak.core.anveshak_socket.AnveshakSocket.send')
def test_AnveshakSocketJSON_send(mock_send, mock_conn):
    """Tests AnveshakSocketJSON.send function works"""

    queue = AnveshakSocketJSON('test_path')

    response = queue.send('test_msg')

    assert isinstance(response, MagicMock)
    mock_conn.assert_called_once_with('test_path')


@pytest.mark.parametrize('raw', [
    True, False
])
@patch('anveshak.core.anveshak_socket.socket.socket.connect')
@patch('anveshak.core.anveshak_socket.AnveshakSocket.receive')
@patch('anveshak.core.anveshak_socket.loads', return_value={'error':0, 'message':None, 'data':'Ok'})
def test_AnveshakSocketJSON_receive(mock_loads, mock_receive, mock_conn, raw):
    """Tests AnveshakSocketJSON.receive function works"""
    queue = AnveshakSocketJSON('test_path')
    response = queue.receive(raw=raw)
    if raw:
        assert isinstance(response, dict)
    else:
        assert isinstance(response, str)
    mock_conn.assert_called_once_with('test_path')


@patch('anveshak.core.anveshak_socket.socket.socket.connect')
@patch('anveshak.core.anveshak_socket.AnveshakSocket.receive')
@patch('anveshak.core.anveshak_socket.loads', return_value={'error':10000, 'message':'Error', 'data':'KO'})
def test_AnveshakSocketJSON_receive_ko(mock_loads, mock_receive, mock_conn):
    """Tests AnveshakSocketJSON.receive function works"""

    queue = AnveshakSocketJSON('test_path')

    with pytest.raises(AnveshakException, match=".* 10000 .*"):
        queue.receive()

    mock_conn.assert_called_once_with('test_path')


@pytest.mark.parametrize('origin, command, parameters', [
    ('origin_sample', 'command_sample', {'sample': 'sample'}),
    (None, 'command_sample', {'sample': 'sample'}),
    ('origin_sample', None, {'sample': 'sample'}),
    ('origin_sample', 'command_sample', None),
    (None, None, None)
])
def test_create_anveshak_socket_message(origin, command, parameters):
    """Test create_anveshak_socket_message function."""
    response_message = create_anveshak_socket_message(origin, command, parameters)
    assert response_message['version'] == SOCKET_COMMUNICATION_PROTOCOL_VERSION
    assert response_message.get('origin') == origin
    assert response_message.get('command') == command
    assert response_message.get('parameters') == parameters
