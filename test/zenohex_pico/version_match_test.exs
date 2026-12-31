defmodule ZenohexPico.VersionMatchTest do
  use ExUnit.Case

  @mise_path "mise.toml"
  @ci_path ".github/workflows/ci.yaml"
  @build_path ".github/workflows/build-atomvm.yaml"
  @release_path ".github/workflows/release-automation.yaml"
  @guide_path "FOR_DEVELOPERS.md"
  @artifact_path "zxp_avm_esp32/zenohex_pico_atomvm_artifact.sh"
  @esp_idf_cmake_path "zxp_avm_esp32/zenoh_pico_component/CMakeLists.txt"
  @esp_idf_readme_path "zxp_avm_esp32/zenoh_pico_component/README.md"

  test "the README dependency example matches the project version on stable releases" do
    project_version = Keyword.fetch!(Mix.Project.config(), :version)
    requirement = version("README.md", ~r/^\s*\{:zenohex_pico,\s*"([^"]+)"/m)

    assert String.starts_with?(requirement, "~> ")
    assert {:ok, _} = Version.parse_requirement(requirement)

    # Pre-releases may keep the README on the latest stable version.
    if Version.parse!(project_version).pre == [] do
      assert requirement == "~> #{project_version}"
    end
  end

  test "the CI matrix includes the Erlang/Elixir pair from mise" do
    pair = ~r/^\s*-\s+otp_version:\s*([\d.]+)\s+elixir_version:\s*([\d.]+)$/m
    pairs = Regex.scan(pair, File.read!(@ci_path), capture: :all_but_first)

    assert [mise_erlang(), mise_elixir()] in pairs
  end

  for path <- [@build_path, @release_path] do
    test "#{path} uses the Erlang and Elixir versions from mise" do
      assert version(unquote(path), ~r/^\s*otp-version:\s*([\d.]+)$/m) == mise_erlang()
      assert version(unquote(path), ~r/^\s*elixir-version:\s*([\d.]+)$/m) == mise_elixir()
    end
  end

  test "the developer guide uses the mise toolchain and matching rebar3 path" do
    erlang = mise_erlang()
    elixir = mise_elixir()
    otp = Version.parse!(erlang).major
    %{major: major, minor: minor} = Version.parse!(elixir)
    build = "#{elixir}-otp-#{otp}"

    assert version(@mise_path, ~r/^elixir = "([^"]+)"$/m) == build
    assert version(@guide_path, ~r/^mise use erlang@(\S+)$/m) == erlang
    assert version(@guide_path, ~r/^mise use elixir@(\S+)$/m) == build
    assert version(@guide_path, ~r/\$MIX_HOME\/elixir\/([^:]+)/) == "#{major}-#{minor}-otp-#{otp}"
  end

  test "AtomVM firmware and developer guide use the locked ESP32 dependency" do
    # The host project does not load the :avm_esp32 dependencies.
    requirement = version("mix.exs", ~r/^\s*\{:atomvm,\s*"([^"]+)"/m)
    {:hex, :atomvm, locked, _, _, _, _, _} = Map.fetch!(Mix.Dep.Lock.read(), :atomvm)
    checkout = ~r/repository: atomvm\/AtomVM\s+ref: (\S+)/

    assert Version.match?(locked, requirement)
    assert version(@build_path, checkout) == "v" <> locked
    assert version(@guide_path, ~r/^cd AtomVM\/?\s+git checkout (\S+)$/m) == "v" <> locked
  end

  test "ESP-IDF activation commands match the firmware build image" do
    image = version(@build_path, ~r/espressif\/idf:(\S+)/)
    activation = ~r/activate_idf_([^"\s]+)\.sh/

    assert version(@guide_path, activation) == image
    assert version(@artifact_path, activation) == image
  end

  test "zenoh-pico versions in documentation and clone instructions match the Mix task" do
    zenoh_pico_version = Mix.Tasks.Compile.ZenohPico.zenoh_pico_version()
    clone_version_pattern = ~r/git clone --branch\s+(\S+)/

    assert version(@ci_path, clone_version_pattern) == zenoh_pico_version
    assert version("README.md", ~r/uses version (\S+) of Zenoh/) == zenoh_pico_version
    assert version(@esp_idf_cmake_path, clone_version_pattern) == zenoh_pico_version
    assert version(@esp_idf_readme_path, clone_version_pattern) == zenoh_pico_version
  end

  defp mise_erlang, do: version(@mise_path, ~r/^erlang = "([\d.]+)"$/m)
  defp mise_elixir, do: version(@mise_path, ~r/^elixir = "([^-]+)-otp-\d+"$/m)

  defp version(path, pattern) do
    matches = Regex.scan(pattern, File.read!(path), capture: :all_but_first)

    case Enum.uniq(matches) do
      [[value]] -> value
      [] -> flunk("No version matching #{inspect(pattern)} in #{path}")
      values -> flunk("Conflicting versions in #{path} (#{inspect(values)})")
    end
  end
end
