@ECHO OFF
color f0
ECHO Running Admin shell

:checkPrivileges 
	NET FILE 1>NUL 2>NUL
	if '%errorlevel%' == '0' ( goto gotPrivileges ) else ( goto getPrivileges ) 
:getPrivileges
:: Not elevated, so re-run with elevation
    	powershell -Command "Start-Process cmd -ArgumentList '/c %~s0 %*' -Verb RunAs"
    	exit /b
:gotPrivileges 
	cls
	TITLE Scan to SMB workstation configurator
	 
ECHO This script will configure windows for scan to shared folder and provide the details to enter into the mfp.
ECHO The Following information is needed to proceed, please enter the following:
	set /P mfpipaddress="Enter the IP address of the MFP: "
	set /P businessname="Enter the name of the business this being installed at: "

ECHO Begin Windows Firewall Configuration
:: Enable Network Discovery
	SET PROFILES=Private,Domain,Public
	netsh advfirewall firewall set rule name="Network Discovery (UPnP-In)" new enable=yes profile=%PROFILES%
	netsh advfirewall firewall set rule name="Network Discovery (UPnP-Out)" new enable=yes profile=%PROFILES%
	netsh advfirewall firewall set rule name="Network Discovery (NB-Name-In)" new enable=yes profile=%PROFILES%
	netsh advfirewall firewall set rule name="Network Discovery (NB-Name-Out)" new enable=yes profile=%PROFILES%
	netsh advfirewall firewall set rule name="Network Discovery (NB-Datagram-In)" new enable=yes profile=%PROFILES%
	netsh advfirewall firewall set rule name="Network Discovery (NB-Datagram-Out)" new enable=yes profile=%PROFILES%
	netsh advfirewall firewall set rule name="Network Discovery (WSD EventsSecure-In)" new enable=yes profile=%PROFILES%
	netsh advfirewall firewall set rule name="Network Discovery (WSD EventsSecure-Out)" new enable=yes profile=%PROFILES%
	netsh advfirewall firewall set rule name="Network Discovery (WSD Events-In)" new enable=yes profile=%PROFILES%
	netsh advfirewall firewall set rule name="Network Discovery (WSD Events-Out)" new enable=yes profile=%PROFILES%
	netsh advfirewall firewall set rule name="Network Discovery (SSDP-In)" new enable=yes profile=%PROFILES%
	netsh advfirewall firewall set rule name="Network Discovery (SSDP-Out)" new enable=yes profile=%PROFILES%
	netsh advfirewall firewall set rule name="Network Discovery (UPnPHost-Out)" new enable=yes profile=%PROFILES%
	netsh advfirewall firewall set rule name="Network Discovery (WSD-In)" new enable=yes profile=%PROFILES%
	netsh advfirewall firewall set rule name="Network Discovery (WSD-Out)" new enable=yes profile=%PROFILES%
	netsh advfirewall firewall set rule name="Network Discovery (LLMNR-UDP-In)" new enable=yes profile=%PROFILES%
	netsh advfirewall firewall set rule name="Network Discovery (LLMNR-UDP-Out)" new enable=yes profile=%PROFILES%
	netsh advfirewall firewall set rule name="Network Discovery (Pub-WSD-In)" new enable=yes profile=%PROFILES%
	netsh advfirewall firewall set rule name="Network Discovery (Pub WSD-Out)" new enable=yes profile=%PROFILES%

:: Enable File & Printer Sharing 
	SET PROFILES=Domain,Private,Public
	netsh advfirewall firewall set rule name="File and Printer Sharing (NB-Session-In)" new enable=yes profile=%PROFILES%
	netsh advfirewall firewall set rule name="File and Printer Sharing (NB-Session-Out)" new enable=yes profile=%PROFILES%
	netsh advfirewall firewall set rule name="File and Printer Sharing (SMB-In)" new enable=yes profile=%PROFILES%
	netsh advfirewall firewall set rule name="File and Printer Sharing (SMB-Out)" new enable=yes profile=%PROFILES%
	netsh advfirewall firewall set rule name="File and Printer Sharing (NB-Name-In)" new enable=yes profile=%PROFILES%
	netsh advfirewall firewall set rule name="File and Printer Sharing (NB-Name-Out)" new enable=yes profile=%PROFILES%
	netsh advfirewall firewall set rule name="File and Printer Sharing (NB-Datagram-In)" new enable=yes profile=%PROFILES%
	netsh advfirewall firewall set rule name="File and Printer Sharing (NB-Datagram-Out)" new enable=yes profile=%PROFILES%
	netsh advfirewall firewall set rule name="File and Printer Sharing (Spooler Service - RPC)" new enable=yes profile=%PROFILES%
	netsh advfirewall firewall set rule name="File and Printer Sharing (Spooler Service - RPC-EPMAP)" new enable=yes profile=%PROFILES%
	netsh advfirewall firewall set rule name="File and Printer Sharing (Echo Request - ICMPv4-In)" new enable=yes profile=%PROFILES%
	netsh advfirewall firewall set rule name="File and Printer Sharing (Echo Request - ICMPv4-Out)" new enable=yes profile=%PROFILES%
	netsh advfirewall firewall set rule name="File and Printer Sharing (Echo Request - ICMPv6-In)" new enable=yes profile=%PROFILES%
	netsh advfirewall firewall set rule name="File and Printer Sharing (Echo Request - ICMPv6-Out)" new enable=yes profile=%PROFILES%
	netsh advfirewall firewall set rule name="File and Printer Sharing (LLMNR-UDP-In)" new enable=yes profile=%PROFILES%
	netsh advfirewall firewall set rule name="File and Printer Sharing (LLMNR-UDP-Out)" new enable=yes profile=%PROFILES%

ECHO Windows Firewall settings updated Successfully
ECHO If they are using third-party firewall workstation software - configure it manually.
:: ----------------------------------------------------------------------
:: The following line will create a new user on the local workstation 
:: with the username Copier and the password %businessname%.Admin000! and will also make  the user not able to change its password, along with setting a
:: comment for the account for admin purposes. This will be a standard user and have access to the scans$ share.

ECHO Configuring local copier account authentication
	net user Copier %businessname%.Admin000! /passwordchg:no /comment:"do not use, modify, or delete this account; it is for authentication purposes only when scanning" /add
ECHO Local account "Copier" successfully created with password of %businessname%.Admin000!
:: The following will remove the copier account from the login screen, set the password to never expire
	wmic path Win32_UserAccount where Name='copier' set PasswordExpires=false
	REG ADD "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon\SpecialAccounts\UserList" /f /v copier /t reg_dword /d 0
ECHO -----------------------------------------------------------------------
:: If needed, the following section will add the copier account to the local administrators group and removes them from the users group
	::net localgroup "Administrators" "copier" /add
	::net localgroup "Users" "copier" /delete
ECHO -----------------------------------------------------------------------
:: The following line will create a scans folder on the root of the system drive
	md %systemdrive%\scans
ECHO %systemdrive%\scans created in the root of the system volume (typically c:\)

:: The following section will create a hidden share of the scans folder, and grant the copier account full rights to it.
	net share scans$=%systemdrive%\scans /GRANT:copier,FULL
	cacls %systemdrive%\scans /E /G copier:f
ECHO C:\scans created, and shared as scans$ 
ECHO Hidden share is now setup, and Copier account now has full control of the share
:: -----------------------------------------------------------------------
:: *New section to create shortcut using VB script created on root
ECHO Creating scans shortcut on all users desktop
	echo Set oWS = WScript.CreateObject("WScript.Shell") > Scans.vbs
	echo sLinkFile = "%PUBLIC%\Desktop\scans.lnk" >> Scans.vbs
	echo Set oLink = oWS.CreateShortcut(sLinkFile) >> Scans.vbs
	echo oLink.TargetPath = "C:\Scans">> Scans.vbs
	echo oLink.Save >> Scans.vbs
	cscript Scans.vbs
	del Scans.vbs
ECHO ----------------------------------------------------------------------
ECHO Opening web interface of specified device in your web browser
	start iexplore.exe http://%mfpipaddress%
ECHO -----------------------------------------------------------------------
ECHO Now go into the web interface of the mfp through the IP and configure 
ECHO scan to SMB/network folder for this workstation with these settings
ECHO -----------------------------------------------------------------------
ECHO For Kyocera, Konica Minolta Devices...
ECHO the SMB Host name is %COMPUTERNAME% 
ECHO the Path is scans$
ECHO the Login User Name is Copier
ECHO the Login Password is %businessname%.Admin000!
ECHO Test a scan and verify working.
ECHO -----------------------------------------------------------------------
ECHO For Canon, HP, Savin, Sharp and other devices that use the full path use...
ECHO \\%COMPUTERNAME%\scans$
ECHO the Login User Name is Copier
ECHO the Login Password is %businessname%.Admin000!
ECHO Test a scan and verify working.
ECHO -----------------------------------------------------------------------
ECHO Copyright Oct 27,2008-2075 TheBeardofKnowledge 
PAUSE