# Delta for nextcloud-account

## Purpose

How the user connects the app to one Nextcloud account: sign-in with Login Flow v2 in the browser, storage of the app password, logout, the logged-out and session-ended states, and access to servers on the local network.

## ADDED Requirements

### Requirement: Sign-in in the default browser

The app SHALL sign in with Nextcloud Login Flow v2 and open the login page in the default browser with a plain `ACTION_VIEW`, so the app never sees the account password. While waiting it SHALL show the filled server field, an indeterminate bar, "Waiting for you to sign in in the browser..." and "Cancel". (D54)

#### Scenario: Starting the sign-in

- **GIVEN** the user is signed out and has entered a server address
- **WHEN** the user taps "Sign in"
- **THEN** the server's login page opens in the default browser
- **AND** the app shows "Waiting for you to sign in in the browser..." with an indeterminate bar and "Cancel"

#### Scenario: Signed in

- **WHEN** the user grants access in the browser and returns to the app
- **THEN** the app stores the app password it received and shows the account as connected
- **AND** if the sign-in was opened from the Nextcloud tab, the app returns to that tab

#### Scenario: Certificate warning in the browser

- **WHEN** the login page is served with a certificate the browser does not trust
- **THEN** the browser shows its own certificate warning

### Requirement: Server address normalisation

The app SHALL normalise the entered server address: add `https://` if no scheme is given, and strip a trailing `/`, `/index.php`, query and fragment. It SHALL reject other schemes, `http://` in release builds and addresses with credentials, with "Enter a valid https address, such as cloud.example.com."

#### Scenario: Address without scheme

- **WHEN** the user enters `cloud.example.com/index.php/`
- **THEN** the app signs in against `https://cloud.example.com`

#### Scenario: Plain http in a release build

- **WHEN** the user enters an `http://` address in a release build
- **THEN** no request is sent
- **AND** the app shows "Enter a valid https address, such as cloud.example.com."

### Requirement: Login checks only in the foreground

The app SHALL check whether the login is complete at once when it returns to the foreground and every 2 s while it stays there, never in the background. Network failures and 5xx answers SHALL only postpone the decision to the next check. The login SHALL expire 20 minutes after its start. (D54)

#### Scenario: Returning from the browser

- **GIVEN** a login is pending
- **WHEN** the app returns to the foreground
- **THEN** it checks the login at once and then every 2 s

#### Scenario: Network failure during a check

- **WHEN** a check fails with a network error or a 5xx answer
- **THEN** the login stays pending and the next check decides

#### Scenario: Login expired

- **WHEN** 20 minutes have passed since the login started, also when the app only returns later
- **THEN** the login ends with "Signing in took too long. Please try again."

### Requirement: Pending login survives a system kill

The app SHALL keep a pending login (server, poll endpoint, poll token, start time) in the saved instance state, so that the login continues when the system killed the app while the user was in the browser. The pending login SHALL NOT be written to the app's files and SHALL be cleared when the login ends. (D54)

#### Scenario: App killed while the user signs in

- **GIVEN** the user is signing in in the browser
- **WHEN** the system kills the app and the user returns to it after granting access
- **THEN** the app continues the same login and signs in

### Requirement: Login tied to the entered server

The app SHALL accept a login only if the poll endpoint and the server address returned by the login have the scheme, host and port of the address the user entered; the poll SHALL NOT follow redirects. Otherwise the login SHALL fail with "This server gave a different address from the one you entered, so you were not signed in. Check the address you entered."

#### Scenario: Server reports another address

- **WHEN** the login returns a server address with another host or port than the one entered
- **THEN** the user is not signed in
- **AND** the app shows "This server gave a different address from the one you entered, so you were not signed in. Check the address you entered."

### Requirement: Encrypted credential storage

The app SHALL store the app password only encrypted, with the key held in the Android Keystore, and SHALL never log it or show it. If the stored data cannot be decrypted or the Keystore cannot be used, the app SHALL treat the user as signed out. (D11)

#### Scenario: Signed in after a restart

- **GIVEN** the user is signed in
- **WHEN** the app is closed and started again
- **THEN** the user is still signed in

#### Scenario: Undecryptable credentials

- **WHEN** the stored credentials cannot be decrypted
- **THEN** the app shows the signed-out state

### Requirement: One account

The app SHALL hold at most one Nextcloud account. A new login SHALL replace the current account, and SHALL start with clean server data (listing cache, upload status, image cache) unless it is provably the same user on the same server. (D14)

#### Scenario: Login as another user

- **GIVEN** the user is signed in as one user
- **WHEN** the user signs in as another user or on another server
- **THEN** the previous account is replaced and its cached server data is wiped

#### Scenario: Login again as the same user

- **WHEN** the user signs in again as the same user on the same server
- **THEN** the new app password replaces the old one and the cached server data is kept

### Requirement: Unused app passwords are revoked

The app SHALL revoke, best effort, every app password it received but does not keep (the user id could not be read, the login was cancelled, or the server did not match), and the password that a new login replaces, but never the one in use.

#### Scenario: Login cancelled after the browser granted access

- **WHEN** the app receives an app password but the login does not end with it stored
- **THEN** the app asks the entered server to revoke that app password

### Requirement: Logout

The app SHALL log out at once and always end logged out: it SHALL wipe the stored credentials, the remote listing cache, the upload status, the remote image cache and the temporary shares, without the screen being able to cancel it. Only then it SHALL ask the server, best effort and in the background, to revoke the app password. (D35)

#### Scenario: Logging out

- **GIVEN** the user is signed in
- **WHEN** the user taps "Log out"
- **THEN** the app shows the signed-out state at once
- **AND** no credentials or server data are left in the app
- **AND** the app password is revoked on the server, so it is gone from the server's security settings

#### Scenario: Logout without a connection

- **WHEN** the user logs out while the server cannot be reached
- **THEN** the app still ends logged out with all local server data wiped

### Requirement: No remote access while logged out

While logged out, the app SHALL NOT access the Nextcloud server at all, and the Nextcloud tab SHALL show a login hint: a cloud tile, "Connect your Nextcloud", "Browse the photos on your own server. You sign in in the browser, so NextGallery never sees your password." and a "Sign in" button that opens the sign-in form. (D35)

#### Scenario: Opening the Nextcloud tab while logged out

- **GIVEN** the user is logged out
- **WHEN** the user opens the Nextcloud tab
- **THEN** the login hint with a "Sign in" button is shown
- **AND** no request goes to any server

#### Scenario: Result of a call after logout

- **WHEN** a remote call ends after its account was logged out or replaced
- **THEN** its result is dropped: listings and shared files of that call are neither stored nor shown

### Requirement: Session ended

When the server rejects the app password (HTTP 401), the remote browser SHALL show an `errorContainer` banner "Your Nextcloud session ended. Sign in again to see new photos." with "Sign in", which opens the sign-in form with the server filled in; a successful login SHALL replace the app password.

#### Scenario: App password revoked on the server

- **GIVEN** the user revoked the app password in the server's settings
- **WHEN** the remote browser loads a folder
- **THEN** it shows the session-ended banner with "Sign in"

#### Scenario: Signing in again

- **WHEN** the user taps "Sign in" on the banner
- **THEN** the sign-in form opens with the server address filled in

### Requirement: Account in Settings

The Settings row "Nextcloud" SHALL show the signed-in account, or "Not connected" while logged out. The Nextcloud settings SHALL show the sign-in form while logged out, and the account with "Connected" and a "Log out" action while signed in.

#### Scenario: Settings while logged out

- **WHEN** the user opens Settings while logged out
- **THEN** the Nextcloud row reads "Not connected"

#### Scenario: Settings while signed in

- **WHEN** the user opens the Nextcloud settings while signed in
- **THEN** they show the login name and server with "Connected" and offer "Log out"

### Requirement: Local network permission

The app SHALL request `ACCESS_LOCAL_NETWORK` when the user starts the login, after the explanation "Servers on your network". If the permission is denied, a connection to a local address SHALL fail with "Can't reach this server on your local network. Allow NextGallery to use the local network in the app settings." instead of a timeout. (D39)

#### Scenario: Starting a login

- **GIVEN** the permission has not been granted yet
- **WHEN** the user starts the login
- **THEN** the app explains why it needs access to servers on the local network and asks for the permission

#### Scenario: Permission denied and a server on the LAN

- **GIVEN** the permission is denied
- **WHEN** the app connects to a server on a local address
- **THEN** it shows "Can't reach this server on your local network. Allow NextGallery to use the local network in the app settings."

#### Scenario: Permission denied and a public server

- **GIVEN** the permission is denied
- **WHEN** the app connects to a server on a public address
- **THEN** the connection works as usual
