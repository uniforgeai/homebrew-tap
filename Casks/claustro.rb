require_relative "../lib/private_github_release_download_strategy"

cask "claustro" do
  version "0.20.2"
  arch arm: "arm64", intel: "amd64"
  on_arm do
    sha256 "3f0b11b0937030d6d0ec04bbfb00953c5a2ebd9c0ee9c1acf9fb0ed967df38a5"
  end
  on_intel do
    sha256 "f4d42050508fad6b66b09dccb3b3a948cce239cc724a1806d18713b12683bf7e"
  end
  url "https://github.com/uniforgeai/claustro/releases/download/v0.20.2/claustro_#{version}_darwin_#{arch}.zip",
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
