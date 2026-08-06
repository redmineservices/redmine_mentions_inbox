# Contributing

Bug reports and pull requests are welcome on GitHub.

## Development

Install the plugin in a supported Redmine checkout, configure the test
database, migrate it, and run:

```sh
RAILS_ENV=test bundle exec rake redmine:plugins:migrate
RAILS_ENV=test bundle exec rake redmine:plugins:test NAME=redmine_mentions_inbox
```

Please include tests for behavior changes. Commits must follow Conventional
Commits, for example `fix: protect private-note notifications`.
