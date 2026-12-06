# Delta for server-trust

## Purpose

Which Nextcloud servers the app trusts and how: HTTPS only, the platform's certificate checks, the warning for unknown or changed certificates, certificates pinned per host, and the limits the app sets on what a server sends.

## ADDED Requirements

### Requirement: HTTPS only

Release builds SHALL connect to the Nextcloud server over HTTPS only: cleartext traffic is disallowed, `http://` addresses are refused, also in URLs returned by the login, and redirects from https to http are not followed. Debug builds MAY allow cleartext traffic. (D19)

#### Scenario: Redirect to plain http

- **WHEN** the server answers a request with a redirect to an `http://` address
- **THEN** the app does not follow the redirect and the request fails

#### Scenario: Login returns an http URL

- **WHEN** the login answer names an `http://` login page or poll endpoint
- **THEN** the login fails without opening it

### Requirement: Platform and user certificates trusted

The app SHALL trust server certificates that chain to a system CA or to a user-installed CA without asking. (D32)

#### Scenario: Certificate from a user-installed CA

- **GIVEN** the user installed their own CA on the phone
- **WHEN** the app connects to a server with a certificate issued by that CA
- **THEN** the connection succeeds without a warning

### Requirement: Warning for an unknown certificate

If the server presents any other certificate (self-signed, unknown CA, expired, hostname mismatch), the app SHALL send nothing to the server and show the dialog "Can't verify this server" with issued to, issued by, valid until and the SHA-256 fingerprint, and the buttons "Trust this certificate" (in `error`) and "Cancel" (filled). (D32)

#### Scenario: Self-signed server

- **WHEN** the app connects to a server with a self-signed certificate it has not pinned
- **THEN** the dialog "Can't verify this server" shows the certificate's subject, issuer, validity and SHA-256 fingerprint
- **AND** no request data has been sent to the server

#### Scenario: Cancel

- **WHEN** the user taps "Cancel"
- **THEN** the call fails and the screen shows "Not connected, because the server's certificate isn't trusted."

### Requirement: Accepted certificate pinned per host

When the user accepts a certificate, the app SHALL pin its SHA-256 fingerprint for exactly that host, retry the call, and from then on trust that certificate for that host, also if its name does not match the host. A pin SHALL NOT apply to any other host. (D32)

#### Scenario: Accepting a certificate

- **WHEN** the user taps "Trust this certificate"
- **THEN** the call is retried and succeeds
- **AND** later connections to that host succeed without a warning

#### Scenario: Pinned certificate on another host

- **WHEN** a server on another host presents the pinned certificate
- **THEN** the app shows the warning for an unknown certificate

### Requirement: Warning for a changed certificate

If a host with a pinned certificate presents a different certificate that the platform does not trust, the app SHALL show "The server's certificate changed", "&lt;host&gt; now shows a different certificate from the one you accepted. If you didn't renew it yourself, someone may be intercepting the connection." with the accepted and the new fingerprint, and the buttons "Trust the new one" and "Disconnect" (filled). (D32)

#### Scenario: Certificate renewed on a self-signed server

- **GIVEN** the user accepted the certificate of `cloud.example.com`
- **WHEN** the server presents another self-signed certificate
- **THEN** the dialog "The server's certificate changed" shows the accepted and the new fingerprint

#### Scenario: Trusting the new certificate

- **WHEN** the user taps "Trust the new one"
- **THEN** the new certificate replaces the pin and the call is retried

### Requirement: Accepted certificates in Settings

Settings SHALL list the accepted certificates under "Accepted certificates" ("Server certificates you chose to trust"), each with a "Remove" action, and show "You haven't accepted any certificates." when there are none. A removed pin SHALL take effect at once, also for open connections. (D32)

#### Scenario: Removing a certificate

- **GIVEN** the user accepted the certificate of a host
- **WHEN** the user removes it in Settings
- **THEN** the next connection to that host shows the warning for an unknown certificate again

### Requirement: Pinned certificates with Certificate Transparency

An accepted self-signed certificate SHALL keep working on Android versions where Certificate Transparency is on by default. (D40)

#### Scenario: Self-signed server on Android 17

- **GIVEN** the user accepted a self-signed certificate
- **WHEN** the app connects to that server on Android 17
- **THEN** the connection succeeds without a warning

### Requirement: Credentials only for the account's server

The app SHALL send the account's credentials only with requests to the account's scheme, host and port, decided again for each redirect, so that a redirect to another host never gets them. Requests that change something on the server SHALL NOT follow redirects.

#### Scenario: Redirect to another host

- **WHEN** the server redirects a request to another host
- **THEN** the request to that host carries no credentials

#### Scenario: Move answered with a redirect

- **WHEN** the server answers a move or delete with a redirect
- **THEN** the app does not repeat the request at the new address

### Requirement: Limits on server responses

The app SHALL limit what it reads from the server: login and OCS answers to 1 MiB, a folder listing to 64 MiB of XML and 100,000 entries. A larger answer, or a listing with a DOCTYPE, SHALL fail the call with a normal error instead of exhausting the memory.

#### Scenario: Oversized listing

- **WHEN** the server sends a folder listing with more than 100,000 entries
- **THEN** the listing fails with an error and the app keeps running

#### Scenario: DOCTYPE in a listing

- **WHEN** a listing contains a DOCTYPE declaration
- **THEN** the listing fails with an error

### Requirement: Server names are not trusted as paths

The app SHALL treat names and paths from the server as untrusted: entries with dot segments or encoded slashes and entries outside the requested folder SHALL be left out of a listing, and a shared file SHALL keep only a sanitised last name part inside the temporary share folder.

#### Scenario: Listing with a dot segment

- **WHEN** a listing contains an entry whose path contains `..` or an encoded slash
- **THEN** that entry is not shown

#### Scenario: Sharing a file with a crafted name

- **WHEN** the user shares a server image whose name contains path separators or control characters
- **THEN** the downloaded file stays inside the temporary share folder
