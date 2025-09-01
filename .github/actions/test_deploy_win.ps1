# Copyright (C) 2015, Anveshak Inc.
#
# This program is free software; you can redistribute it
# and/or modify it under the terms of the GNU General Public
# License (version 2) as published by the FSF - Free Software
# Foundation.

$VERSION = Get-Content src/VERSION
[version]$VERSION = $VERSION -replace '[v]',''
$MAJOR=$VERSION.Major
$MINOR=$VERSION.Minor
$SHA= git rev-parse --short $args[0]

$TEST_ARRAY=@( 
              @("ANVESHAK_MANAGER ", "1.1.1.1", "<address>", "</address>"), 
              @("ANVESHAK_MANAGER_PORT ", "7777", "<port>", "</port>"),
              @("ANVESHAK_PROTOCOL ", "udp", "<protocol>", "</protocol>"),
              @("ANVESHAK_REGISTRATION_SERVER ", "2.2.2.2", "<manager_address>", "</manager_address>"),
              @("ANVESHAK_REGISTRATION_PORT ", "8888", "<port>", "</port>"),
              @("ANVESHAK_REGISTRATION_PASSWORD ", "password", "<password>", "</password>"),
              @("ANVESHAK_KEEP_ALIVE_INTERVAL ", "10", "<notify_time>", "</notify_time>"),
              @("ANVESHAK_TIME_RECONNECT ", "10", "<time-reconnect>", "</time-reconnect>"),
              @("ANVESHAK_REGISTRATION_CA ", "/var/ossec/etc/testsslmanager.cert", "<server_ca_path>", "</server_ca_path>"),
              @("ANVESHAK_REGISTRATION_CERTIFICATE ", "/var/ossec/etc/testsslmanager.cert", "<agent_certificate_path>", "</agent_certificate_path>"),
              @("ANVESHAK_REGISTRATION_KEY ", "/var/ossec/etc/testsslmanager.key", "<agent_key_path>", "</agent_key_path>"),
              @("ANVESHAK_AGENT_NAME ", "test-agent", "<agent_name>", "</agent_name>"),
              @("ANVESHAK_AGENT_GROUP ", "test-group", "<groups>", "</groups>"),
              @("ENROLLMENT_DELAY ", "10", "<delay_after_enrollment>", "</delay_after_enrollment>")
)

function install_anveshak($vars)
{

    Write-Output "Testing the following variables $vars"
    Start-Process  C:\Windows\System32\msiexec.exe -ArgumentList  "/i anveshak-agent-$VERSION-0.commit$SHA.msi /qn $vars" -wait
    
}

function remove_anveshak
{

    Start-Process  C:\Windows\System32\msiexec.exe -ArgumentList "/x anveshak-agent-$VERSION-commit$SHA.msi /qn" -wait

}

function test($vars)
{

  For ($i=0; $i -lt $TEST_ARRAY.Length; $i++) {
    if($vars.Contains($TEST_ARRAY[$i][0])) {
      if ( ($TEST_ARRAY[$i][0] -eq "ANVESHAK_MANAGER ") -OR ($TEST_ARRAY[$i][0] -eq "ANVESHAK_PROTOCOL ") ) {
        $LIST = $TEST_ARRAY[$i][1].split(",")
        For ($j=0; $j -lt $LIST.Length; $j++) {
          $SEL = Select-String -Path 'C:\Program Files (x86)\ossec-agent\ossec.conf' -Pattern "$($TEST_ARRAY[$i][2])$($LIST[$j])$($TEST_ARRAY[$i][3])"
          if($SEL -ne $null) {
            Write-Output "The variable $($TEST_ARRAY[$i][0]) is set correctly"
          }
          if($SEL -eq $null) {
            Write-Output "The variable $($TEST_ARRAY[$i][0]) is not set correctly"
            exit 1
          }
        }
      }
      ElseIf ( ($TEST_ARRAY[$i][0] -eq "ANVESHAK_REGISTRATION_PASSWORD ") ) {
        if (Test-Path 'C:\Program Files (x86)\ossec-agent\authd.pass'){
          $SEL = Select-String -Path 'C:\Program Files (x86)\ossec-agent\authd.pass' -Pattern "$($TEST_ARRAY[$i][1])"
          if($SEL -ne $null) {
            Write-Output "The variable $($TEST_ARRAY[$i][0]) is set correctly"
          }
          if($SEL -eq $null) {
            Write-Output "The variable $($TEST_ARRAY[$i][0]) is not set correctly"
            exit 1
          }
        }
        else
        {
          Write-Output "ANVESHAK_REGISTRATION_PASSWORD is not correct"
          exit 1
        }
      }
      Else {
        $SEL = Select-String -Path 'C:\Program Files (x86)\ossec-agent\ossec.conf' -Pattern "$($TEST_ARRAY[$i][2])$($TEST_ARRAY[$i][1])$($TEST_ARRAY[$i][3])"
        if($SEL -ne $null) {
          Write-Output "The variable $($TEST_ARRAY[$i][0]) is set correctly"
        }
        if($SEL -eq $null) {
          Write-Output "The variable $($TEST_ARRAY[$i][0]) is not set correctly"
          exit 1
        }
      }
    }
  }

}

Write-Output "Download package: https://s3.us-west-1.amazonaws.com/packages-dev.anveshak.com/warehouse/pullrequests/$MAJOR.$MINOR/windows/anveshak-agent-$VERSION-0.commit$SHA.msi"
Invoke-WebRequest -Uri "https://s3.us-west-1.amazonaws.com/packages-dev.anveshak.com/warehouse/pullrequests/$MAJOR.$MINOR/windows/anveshak-agent-$VERSION-0.commit$SHA.msi" -OutFile "anveshak-agent-$VERSION-0.commit$SHA.msi"

install_anveshak "ANVESHAK_MANAGER=1.1.1.1 ANVESHAK_MANAGER_PORT=7777 ANVESHAK_PROTOCOL=udp ANVESHAK_REGISTRATION_SERVER=2.2.2.2 ANVESHAK_REGISTRATION_PORT=8888 ANVESHAK_REGISTRATION_PASSWORD=password ANVESHAK_KEEP_ALIVE_INTERVAL=10 ANVESHAK_TIME_RECONNECT=10 ANVESHAK_REGISTRATION_CA=/var/ossec/etc/testsslmanager.cert ANVESHAK_REGISTRATION_CERTIFICATE=/var/ossec/etc/testsslmanager.cert ANVESHAK_REGISTRATION_KEY=/var/ossec/etc/testsslmanager.key ANVESHAK_AGENT_NAME=test-agent ANVESHAK_AGENT_GROUP=test-group ENROLLMENT_DELAY=10" 
test "ANVESHAK_MANAGER ANVESHAK_MANAGER_PORT ANVESHAK_PROTOCOL ANVESHAK_REGISTRATION_SERVER ANVESHAK_REGISTRATION_PORT ANVESHAK_REGISTRATION_PASSWORD ANVESHAK_KEEP_ALIVE_INTERVAL ANVESHAK_TIME_RECONNECT ANVESHAK_REGISTRATION_CA ANVESHAK_REGISTRATION_CERTIFICATE ANVESHAK_REGISTRATION_KEY ANVESHAK_AGENT_NAME ANVESHAK_AGENT_GROUP ENROLLMENT_DELAY " 
remove_anveshak

install_anveshak "ANVESHAK_MANAGER=1.1.1.1"
test "ANVESHAK_MANAGER "
remove_anveshak

install_anveshak "ANVESHAK_MANAGER_PORT=7777"
test "ANVESHAK_MANAGER_PORT "
remove_anveshak

install_anveshak "ANVESHAK_PROTOCOL=udp"
test "ANVESHAK_PROTOCOL "
remove_anveshak

install_anveshak "ANVESHAK_REGISTRATION_SERVER=2.2.2.2"
test "ANVESHAK_REGISTRATION_SERVER "
remove_anveshak

install_anveshak "ANVESHAK_REGISTRATION_PORT=8888"
test "ANVESHAK_REGISTRATION_PORT "
remove_anveshak

install_anveshak "ANVESHAK_REGISTRATION_PASSWORD=password"
test "ANVESHAK_REGISTRATION_PASSWORD "
remove_anveshak

install_anveshak "ANVESHAK_KEEP_ALIVE_INTERVAL=10"
test "ANVESHAK_KEEP_ALIVE_INTERVAL "
remove_anveshak

install_anveshak "ANVESHAK_TIME_RECONNECT=10"
test "ANVESHAK_TIME_RECONNECT "
remove_anveshak

install_anveshak "ANVESHAK_REGISTRATION_CA=/var/ossec/etc/testsslmanager.cert"
test "ANVESHAK_REGISTRATION_CA "
remove_anveshak

install_anveshak "ANVESHAK_REGISTRATION_CERTIFICATE=/var/ossec/etc/testsslmanager.cert"
test "ANVESHAK_REGISTRATION_CERTIFICATE "
remove_anveshak

install_anveshak "ANVESHAK_REGISTRATION_KEY=/var/ossec/etc/testsslmanager.key"
test "ANVESHAK_REGISTRATION_KEY "
remove_anveshak

install_anveshak "ANVESHAK_AGENT_NAME=test-agent"
test "ANVESHAK_AGENT_NAME "
remove_anveshak

install_anveshak "ANVESHAK_AGENT_GROUP=test-group"
test "ANVESHAK_AGENT_GROUP "
remove_anveshak

install_anveshak "ENROLLMENT_DELAY=10"
test "ENROLLMENT_DELAY "
remove_anveshak
