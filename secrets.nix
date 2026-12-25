let
  ari = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIDdRSMk+ktnGcaa9KtGytKkQJ7zyHo/D2uj67snR9M2C ari@fwbook";
  minipc1 = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIP42vtV9Qo7q5F9M/rCGD/TIZG3d0mm1uP6lMvy3zF/a root@nixos";
  minipc2 = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIDqi2WT0pa8m+kZNN2Rrg1F01zwTvkCwD3wjSOBNvSjz root@nixos";
  minipc3 = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIEbvoe/UvhpRSWVXMCyj/qzuR7WnJdNF7CYRmmJE3yYu root@minisf1";
  terra1 = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIHBKI8gqd7DDubShle4D3JGq61BP1NBKCZ81V3C9uyym root@nixos";
  fwdesk = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIHbBcdMpNPaELUzHRIoRkTUQde+mBQ87Ra2R+974FuUy root@hl-fwdesk";
  bigbox1 = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFl5xiH4aFlmDWdoU+KmERLYOeOQK2aKP7jenY2G3rFb root@nixos";
  bigbox2 = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIL6l6VqQ23PkGkWVABBoLp1KA6PzkX5oKTy5RBHbQXet root@hl-bigbox2";
  hermenix = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPfMrT6dDPw3+J22k3X5aR9ERQ8RMRLeBGgqQjmuL7EI hermenix@lab";
  fws1 = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIM6r0AIJyTlE+U6K97GijzAP4jNaAueVlwXbeMpEMcpe root@hl-fws1";
  diagnix = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPKsgkysVa3BiJQkUjiyESwjoi9ZMmUiWEB66JlbgIrO nbot-diagnix";
in
{
  "secrets/dns-addresses.conf.age".publicKeys = [
    ari
    minipc1
    minipc2
    minipc3
    terra1
    fwdesk
    hermenix
  ];

  # Decrypted at deploy time by the user running `skyg openwrt`
  "secrets/glmain.json.age".publicKeys = [ ari hermenix ];

  # Hermes envs
  "secrets/hermes-env.age".publicKeys = [ ari fwdesk ];
  "secrets/iu-project.age".publicKeys = [ ari minipc1 ];

  # nbot (master on fwdesk, worker on fws1)
  "secrets/nbot-slack.age".publicKeys = [ ari fwdesk ];
  "secrets/nbot-goose.age".publicKeys = [ ari fwdesk ];
  "secrets/nbot-cluster.age".publicKeys = [ ari fwdesk ];
  "secrets/nbot-cluster-hl-fws1.age".publicKeys = [ ari fws1 ];

  "secrets/github-runner-token-fws1.age".publicKeys = [ ari fws1 ];
  "secrets/github-looprail-runner-token-fws1.age".publicKeys = [ ari fws1 ];
  "secrets/github-looprail-runner-token-fwdesk.age".publicKeys = [ ari fwdesk ];
  "secrets/github-looprail-runner-token-minipc1.age".publicKeys = [ ari minipc1 ];
  "secrets/github-looprail-runner-token-minipc2.age".publicKeys = [ ari minipc2 ];
  "secrets/github-looprail-runner-token-minipc3.age".publicKeys = [ ari minipc3 ];

  # Buzz stack env (minipc1)
  "secrets/buzz-env.age".publicKeys = [ ari minipc1 ];

  # Cloudflare DNS API token for ACME DNS-01 (skyg.server.acme)
  "secrets/cloudflare-dns.age".publicKeys = [ ari minipc1 minipc3 ];

  # stack compose definition — minipc2
  "secrets/stack1.age".publicKeys = [ ari minipc2 hermenix ];
  "secrets/stack2.age".publicKeys = [ ari minipc2 hermenix ];
  "secrets/scrypted-envs.age".publicKeys = [ ari minipc2 ];

  # portainer agent envs
  "secrets/portainer-agent-bigbox1.age".publicKeys = [ ari bigbox1 ];
  "secrets/portainer-agent-minipc1.age".publicKeys = [ ari minipc1 ];
  "secrets/portainer-agent-minipc3.age".publicKeys = [ ari minipc3 ];
  "secrets/lab-ca-key.age".publicKeys = [ ari ];
  "secrets/buzz-tls-key.age".publicKeys = [ ari minipc1 ];
  "secrets/portainer-tls-key.age".publicKeys = [ ari minipc2 ];

  # buildbot-nix CI (master on minipc3, workers on minipc3 + fwdesk)
  "secrets/buildbot-worker-password-minipc3.age".publicKeys = [ ari minipc3 ];
  "secrets/buildbot-worker-password-fwdesk.age".publicKeys = [ ari minipc3 fwdesk ];
  "secrets/buildbot-gitea-token.age".publicKeys = [ ari minipc3 ];
  "secrets/buildbot-gitea-webhook-secret.age".publicKeys = [ ari minipc3 ];
  "secrets/buildbot-gitea-oauth-secret.age".publicKeys = [ ari minipc3 ];

  # immich
  "secrets/immich-shared.age".publicKeys = [ ari bigbox2 ];

  # Signing key of the lab Nix cache (harmonia on bigbox2)
  "secrets/nix-cache-key.age".publicKeys = [ ari bigbox2 ];

  # Grafana signing key (settings.security.secret_key) on hl-minipc1
  "secrets/grafana-secret-key.age".publicKeys = [ ari minipc1 ];

  # skyg-linux-tracker peer tokens. fwdesk is the primary and replays them;
  # each one is a `consolidator-fwdesk` token minted on that peer.
  "secrets/linux-tracker-peer-minipc1.age".publicKeys = [ ari fwdesk ];
  "secrets/linux-tracker-peer-minipc2.age".publicKeys = [ ari fwdesk ];
  "secrets/linux-tracker-peer-minipc3.age".publicKeys = [ ari fwdesk ];
  "secrets/linux-tracker-peer-bigbox1.age".publicKeys = [ ari fwdesk ];
  "secrets/linux-tracker-peer-bigbox2.age".publicKeys = [ ari fwdesk ];
  "secrets/linux-tracker-peer-terra1.age".publicKeys = [ ari fwdesk ];

  # Unami App
  "secrets/umami-app-secret.age".publicKeys = [ ari minipc2 ];
}
