{
  flake.nixosModules.greetd =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      services.greetd = {
        enable = true;
        useTextGreeter = true;
        restart = true;
        settings = {
          default_session =
            let
              desktops = config.services.displayManager.sessionData.desktops;
            in
            {
              command = "${pkgs.tuigreet}/bin/tuigreet --sessions ${desktops}/share/xsessions:${desktops}/share/wayland-sessions --remember --remember-user-session";
              user = "greeter";
            };
        };
      };

      # PAM configuration to allow greetd to manage user sessions and integrate with gnome-keyring.
      security.pam.services = {
        greetd.enableGnomeKeyring = true;
        login.enableGnomeKeyring = true;

        # A mistyped password is stashed by gnome_keyring when the login then succeeds by fingerprint.
        # Answering the following "no longer matches" dialog re-encrypts the login keyring with that typo.
        # Skip gnome_keyring when unix-early fails; the skip count of 1 requires it to sit directly after unix-early.
        # pam_setcred replays a jump as required, so likeauth would turn unix-early's failure into a setcred failure.
        login.rules.auth = {
          unix-early = {
            control = lib.mkForce "[success=ok default=1]";
            settings.likeauth = lib.mkForce false;
          };
          gnome_keyring.order = config.security.pam.services.login.rules.auth.unix-early.order + 1;
        };
      };
    };
}
