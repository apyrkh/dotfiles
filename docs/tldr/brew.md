# brew

```sh
brew install <package>         # Install a package
brew upgrade                   # Upgrade all packages
brew upgrade <package>         # Upgrade a specific package

brew uninstall <package>       # Uninstall a package
brew cleanup                   # Remove outdated versions

brew tap                       # List tapped repositories
brew tap <user/repo>           # Add (tap) a third-party repository
brew untap <user/repo>         # Remove (untap) a tapped repository

brew doctor                    # Check system for potential issues
brew config                    # Show Homebrew system configuration
brew outdated                  # List outdated packages
brew list                      # List installed formulae
brew list --cask               # List installed casks (GUI apps)
brew leaves --installed-on-request  # Top-level packages you asked for
brew missing                   # List formulae with missing dependencies
brew uses --installed <pkg>    # What depends on a package

brew services list             # Show background services managed by Homebrew
brew services start <service>  # Start a background service
brew services stop <service>   # Stop a service
```
