# Redmine Mentions Inbox

[![Test](https://github.com/redmineservices/redmine_mentions_inbox/actions/workflows/test.yml/badge.svg)](https://github.com/redmineservices/redmine_mentions_inbox/actions/workflows/test.yml)
[![Redmine](https://img.shields.io/badge/Redmine-5.0%20%7C%205.1%20%7C%206.0%20%7C%206.1-b32024)](https://www.redmine.org/)
[![Ruby](https://img.shields.io/badge/Ruby-3.1%2B-CC342D)](https://www.ruby-lang.org/)
[![License](https://img.shields.io/badge/License-GPL--2.0-blue.svg)](LICENSE)

Redmine Mentions Inbox adds a small in-app inbox for the `@username` mentions
that Redmine already detects. It gives logged-in users a persistent list of
mentions without requiring Redis, WebSockets, a message broker, or an external
notification service.

## Features

- Account-menu link with an unread counter.
- Inbox ordered by most recent mention.
- Unread and project filters.
- Direct links to the issue or exact comment.
- Mark one mention or all mentions as read.
- Restore a mention to unread.
- Notifications for issue descriptions and issue comments.
- Private-note and issue visibility checks both when the notification is
  created and whenever it is displayed.
- Configurable retention period and a cleanup task.
- English and Spanish translations.

The plugin intentionally does not generate notifications for every issue
change. Version 1.0 is focused only on explicit user mentions.

## Compatibility

| Redmine | Ruby used by CI |
|---|---|
| 5.0.x | 3.1 |
| 5.1.x | 3.2 |
| 6.0.x | 3.3 |
| 6.1.x | 3.3 |

## Installation

Clone the plugin into the Redmine plugin directory:

```sh
cd /path/to/redmine/plugins
git clone https://github.com/redmineservices/redmine_mentions_inbox.git
cd ..
bundle exec rake redmine:plugins:migrate RAILS_ENV=production
```

Restart Redmine. The **Mentions** entry will appear in the account menu for
every logged-in user. No role configuration is required.

## Cleanup

The default retention period is 180 days and can be changed under
**Administration → Plugins → Redmine Mentions Inbox → Configure**.

Run the cleanup task manually or from cron:

```sh
bundle exec rake redmine:mentions_inbox:cleanup RAILS_ENV=production
```

## Privacy and security

The plugin stores references to the issue, comment, author, and recipient. It
does not duplicate the issue description or comment text. Before listing or
opening a notification, it evaluates the current Redmine permissions again.
Losing access to an issue or private note therefore also removes access through
the inbox.

## Limitations

- Version 1.0 covers issue descriptions and issue comments. Wiki mentions are
  not stored in the inbox yet.
- The counter is refreshed when a Redmine page is loaded. There is no
  background polling or real-time transport.
- Existing historical mentions are not imported during installation.

## License

Copyright (C) Redmine Services. Released under the GNU General Public License
version 2.0.


## Redmine Services

[View the screenshot and usage example](https://www.redmineservices.com/en/plugins/mentions-inbox.html). For help with integrating mentions into team routines, [contact Redmine Services](https://www.redmineservices.com/en/plugins/mentions-inbox.html#contact).
