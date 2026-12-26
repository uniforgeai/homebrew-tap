require_relative "../lib/private_github_release_download_strategy"

cask "claustro" do
  version "0.21.0"
  arch arm: "arm64", intel: "amd64"
  on_arm do
    sha256 "768b87dbfa4b6fd5051c31cc2ca8fa29a3853e2ded4901b0de39c175ca9a2b24"
  end
  on_intel do
    sha256 "c07b31d9220fda35daeec46cf4a4c3a357942b207251266a443f9ce6f5731c17"
  end
  url "https://github.com/uniforgeai/claustro/releases/download/v0.21.0/claustro_#{version}_darwin_#{arch}.zip",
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
