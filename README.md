Script for Copier Company installers to use for client installations of an MFD/MFP/Network Scanner

DO NOT, FOR THE LOVE OF GOD, USE THIS AS-IS WITHOUT CHANGING THE PWD SCHEME!!!
While there is a variable request for the first part on the authentication (client name), the second part is static.  This at least introduces unique scheme per client, but still.

This is script for configuring a Windows workstation for scan to smb / scan to network folder from an MFP/printer/scanner utilizing a hidden network share.
The script is ONLY made for situations where the customer does not have a domain server and authentication is performed directly to the standalone workstation; usually SMB clients.

I created this script back in my mfp installer days when I saw fragmentation in installation methods, delays on installs from manual configuration methods, and profit decline from labor costs not included by the sales rep.

Although there are comments in the script, here's a SCRIPT WALKTHROUGH

The script performs tasks that require admin access, so first it checks if its run as admin, and if not, will elevate.

It then asks for input for the mfp/copier ip address (which should already be done before going to the workstations), 
this is simply used to automatically open the web interface for the device near the end of the script... no big issue if it's not available yet.

It also asks you for the Name of the business this is being installed at:   THIS IS CASE AND CHARACTER SENSITIVE and will be used to create part of the password for the local computer account that will be used for authenticating from the MFP to the PC over the network.

The next section configures the windows firewall rules to allow SMB, Network Discovery, and other firewall rules that will allow scan to shared folder.

Next step is it creates a local user account on the workstation named copier, and sets the password using the "name of the business entered".Adminxxxx schema.  
I HIGHLY recommend you change that ending portion of .Adminxxxx to something more secure or customized to your needs.

... to be continued.
