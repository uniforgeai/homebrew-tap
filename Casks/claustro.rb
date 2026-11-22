require_relative "../lib/private_github_release_download_strategy"

cask "claustro" do
  version "0.20.0"
  arch arm: "arm64", intel: "amd64"
  on_arm do
    sha256 "2d0c32549a9a4683da219349961e9453586ccc72f85b7cb5a2fa35df76151dd8"
  end
  on_intel do
    sha256 "3840b60e544c15160ff9f169b6301aaa6f259c9da6daa657222aed7d5f6203a8"
  end
  url "https://github.com/uniforgeai/claustro/releases/download/v0.20.0/claustro_#{version}_darwin_#{arch}.zip",
      using: GitHubPrivateRepositoryReleaseDownloadStrategy
  name "Claustro"
  desc "Disposable Docker sandboxes with T3 and direct ACP"
  homepage "https://github.com/uniforgeai/claustro"
  depends_on macos: ">= :ventura"

  preflight do
    # The download is still quarantined. Only an existing installation can
    # check daemon safety before the user authorizes the new binaries.
    executable = "#{HOMEBREW_PREFIX}/bin/claustro"
    if File.executable?(executable)
      system_command executable, args: ["update", "--check-prepared"], sudo: false, must_succeed: true
    end
  end

  binary "claustro"
  binary "claustrod"

  uninstall_preflight do
    executable = "#{staged_path}/claustro"
    if File.executable?(executable)
      system_command executable,
                     args: ["update", "--check-prepared"],
                     sudo: false, must_succeed: true
    end
  end

  caveats <<~EOS
    Finish active work and stop claustrod before claustro update or uninstall.
    Legacy services must be stopped with the original CLI or service manager. User data and sandboxes are kept.
  EOS
end
