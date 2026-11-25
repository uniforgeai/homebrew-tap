require_relative "../lib/private_github_release_download_strategy"

cask "claustro" do
  version "0.20.1"
  arch arm: "arm64", intel: "amd64"
  on_arm do
    sha256 "7fa18af31a92c5317129c5667f8ead1523b5daf333da173d7fcf3e1dbb7a1bcc"
  end
  on_intel do
    sha256 "034a598a5d3638c2c0afec7a2e436826ce902a7d07bbd1ea03f401c2d18c41d6"
  end
  url "https://github.com/uniforgeai/claustro/releases/download/v0.20.1/claustro_#{version}_darwin_#{arch}.zip",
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
