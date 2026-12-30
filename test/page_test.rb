require "test_helper"

class PageTest < Minitest::Test
  def faq(**opts) = Site.html(Site.build(**opts), "/faq/")

  def test_house_style_frame
    d = faq
    assert_equal "Ask Game Control", d.at_css("h1.sky-title").text.strip
    assert_equal [["HOME", "/"], ["REGISTER", "/register/"], ["FAQ", "/faq/"], ["HISTORY", "/history/"], ["CONTACT", "/contact/"]],
                 d.css("nav.yellow-nav a").map { [_1.text.strip, _1["href"]] }
    assert_equal "/faq/", d.at_css('nav.yellow-nav a[aria-current="page"]')["href"]
    assert d.at_css("main.panel")
  end

  def test_primary_button_follows_phase
    assert_equal ["MANUAL", "/manual/"], faq(config: {"phase" => "game"}).css("nav.yellow-nav a")[1].then { [_1.text.strip, _1["href"]] }
    assert_equal ["CLUES", "/clues/"],   faq(config: {"phase" => "after"}).css("nav.yellow-nav a")[1].then { [_1.text.strip, _1["href"]] }
  end

  def test_faq_anchors_and_email
    d = faq
    assert d.at_css("#parents"), "GAC Parents panel links here"
    assert d.at_css("#game-control"), "Meet Game Control links here"
    assert_equal ["mailto:getaclueatl@gmail.com"], d.css('a[href^="mailto:"]').map { _1["href"] }.uniq
    refute_includes d.text, "2024"
  end

  def test_hunt_date_tbd_and_set # Review Focus 1
    tbd = faq(config: {"hunt" => {"date" => "TBD", "start_time" => "TBD", "location_name" => "TBD"}})
    assert_includes tbd.text, "Spring 2027, exact date coming soon"
    refute_includes tbd.at_css("main").text, "TBD"
    assert_includes faq.text, "April 3, 2027. The game starts at 8am."
  end

  def test_malformed_hunt_date_reads_as_coming_soon # Review Focus 1
    assert_includes faq(config: {"hunt" => {"year" => 2027, "date" => "2027-02-30"}}).text, "Spring 2027, exact date coming soon"
  end

  def test_empty_optional_urls_render_no_links
    d = faq(config: {"hunt" => {"year" => 2027, "date" => "TBD", "location_name" => "the Couch Building", "location_map_url" => ""}})
    assert_includes d.text, "the Couch Building"
    assert_empty d.css('main a[href=""]'), "empty location_map_url must not become a link"
  end

  def home(**opts) = Site.html(Site.build(**opts), "/")

  def test_decorative_art_is_hidden_from_screen_readers
    assert home.at_css('.gc-circle .art-emoji[aria-hidden="true"]')
    refute home.at_css('[aria-label=""]')
  end

  def test_art_falls_back_to_emoji_and_uses_any_extension # Review Focus 4
    assert home.at_css(".gc-circle .art-emoji")
    with_art = home(files: {"assets/art/game-control.jpg" => "jpg"})
    assert_equal "/assets/art/game-control.jpg", with_art.at_css(".gc-circle img.art")["src"]
  end

  def test_art_browsers_cannot_show_falls_back_to_emoji # review finding 4
    heic = home(files: {"assets/art/game-control.heic" => "heic"})
    assert_nil heic.at_css(".gc-circle img"), "an iPhone .heic would be a broken image"
    assert heic.at_css(".gc-circle .art-emoji")
    assert_equal "/assets/art/game-control.JPG", home(files: {"assets/art/game-control.JPG" => "jpg"}).at_css(".gc-circle img.art")["src"]
  end

  def test_gac_parents_is_capitalized
    assert_includes faq.at_css("#parents").text, "GAC Parents"
    assert_equal "GAC Parents", Site.html(Site.build, "/").at_css('.promos a[href="/faq/#parents"] b').text
  end
end
