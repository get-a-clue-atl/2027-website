require "test_helper"

class ChromeTest < Minitest::Test
  def doc = Site.html(Site.build, "/")

  def test_top_links
    links = doc.css("nav.toplinks a").map { [_1.text.strip, _1["href"]] }
    assert_equal [["Get A Clue is April 3rd", "/countdown/"], ["CONTACT", "/contact/"], ["HELP", "/faq/"]], links
    tbd = Site.html(Site.build(config: {"hunt" => {"date" => "TBD"}}), "/")
    assert_equal "COUNTDOWN", tbd.at_css("nav.toplinks a").text.strip
  end

  def test_footer_is_just_the_sponsor_line # Vanessa: no legal links, no copyright line
    assert_equal "Get A Clue is made possible by Viewers Like You. Thank You!", doc.at_css("footer").text.gsub(/\s+/, " ").strip
    assert_empty doc.css("footer a")
    refute File.exist?(File.join(Site.build, "fine-print", "index.html")), "nothing links to the fine print now"
  end

  def test_logo_links_home
    assert_equal "/", doc.at_css("a.logo")["href"]
  end

  def test_logo_is_a_swappable_placeholder
    assert doc.at_css("a.logo .art-emoji"), "placeholder until assets/art/logo.* exists"
    with_logo = Site.html(Site.build(files: {"assets/art/logo.png" => "png"}), "/")
    assert_equal "/assets/art/logo.png", with_logo.at_css("a.logo img.art")["src"]
  end

  def test_2025_easter_eggs_are_gone # Vanessa's call: Secrets, Research, Clifford don't fit this theme
    dest = Site.build
    %w[secrets research clifford].each { refute File.exist?(File.join(dest, _1, "index.html")), "/#{_1}/" }
  end

  def test_no_mascot_or_speech_bubbles_anywhere # Vanessa's call: no mascot, no intro bubble
    dest = Site.build
    pages = Dir.glob("**/*.html", base: dest).select { Nokogiri::HTML(File.read(File.join(dest, _1))).at_css(".mascot, .bubble, .intro") }
    assert_empty pages
  end

  def test_fixture_builds_ignore_real_clues_manual_and_art # review finding 2
    # On the game-day and clues branches, and once real art lands, these exist for real.
    # Fixture builds must not see them, or the tests that supply their own go red.
    planted = %w[_clues/zz-real.md assets/manual.pdf assets/art/zz-real.png].map { File.join(Site::ROOT, _1) }.reject { File.exist?(_1) }
    made_dirs = planted.map { File.dirname(_1) }.uniq.reject { Dir.exist?(_1) }
    planted.each { FileUtils.mkdir_p(File.dirname(_1)); File.write(_1, _1.end_with?(".md") ? "---\ntitle: Real\n---\n" : "x") }
    dest = Site.build(config: {"phase" => "game", "description" => "real-files probe"})
    %w[clues/zz-real/index.html assets/manual.pdf assets/art/zz-real.png].each { refute File.exist?(File.join(dest, _1)), _1 }
  ensure
    planted.each { FileUtils.rm_f(_1) }
    made_dirs.each { Dir.rmdir(_1) if Dir.exist?(_1) && Dir.empty?(_1) }
  end

  def test_phase_typo_fails_the_build # review finding 3: a web-editor edit skips rake test
    %w[Game During].each do |typo|
      error = assert_raises(RuntimeError) { Site.build(config: {"phase" => typo}) }
      assert_match(/phase.*must.*be.*before.*game.*or.*after/, error.message)
    end
  end

  def test_committed_phase_is_valid # Review Focus 3
    phase = YAML.load_file(File.join(Site::ROOT, "_config.yml"))["phase"]
    assert_includes %w[before game after], phase
  end
end
