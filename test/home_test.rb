require "test_helper"

class HomeTest < Minitest::Test
  def home(**o) = Site.html(Site.build(**o), "/")
  def pairs(nodes) = nodes.map { [_1.text.gsub(/\s+/, " ").strip, _1["href"]] }

  def test_scene_before
    d = home
    assert d.at_css(".stage .hub")
    assert_equal [["REGISTER", "/register/"], ["FAQ", "/faq/"], ["HISTORY", "/history/"]], pairs(d.css(".stage .bar a"))
    meds = d.css(".stage a.medallion")
    assert_equal ["/register/", "/countdown/", "/history/"], meds.map { _1["href"] }
    assert meds[1].at_css('[data-countdown="2027-04-03"]')
    assert_equal "/register/", d.at_css(".stage a.go-circle")["href"]
    assert_equal "/faq/#game-control", d.at_css(".stage a.gc-circle")["href"]
  end

  def test_scene_after
    d = home(config: {"phase" => "after"})
    assert_equal ["CLUES", "/clues/"], pairs(d.css(".stage .bar a")).first
    assert_equal ["/clues/", "/clues/"], d.css(".stage a.medallion").first(2).map { _1["href"] }
    assert_includes d.css(".stage a.medallion")[1].text, "SEE THE CLUES"
  end

  def test_phones_use_the_pictures_own_buttons # Vanessa: in proportion with the corner circles
    assert_nil home.at_css(".mobile-bar"), "no separate px-sized phone bar; the stage bar scales with the scene"
    phone = File.read(File.join(Site::ROOT, "assets/css/home.css"))[/@media \(max-width: 639px\) \{.*?\n\}/m]
    assert_includes phone, ".bar .hl-3 { display: none; }", "phones keep the primary button and FAQ only"
  end

  def test_history_medallion_has_no_subtitle # Vanessa's call
    assert_nil home.at_css(".med-history small")
  end

  def test_white_text_on_bright_buttons_is_outlined # review finding 8: white on gold is ~1.5:1
    css = File.read(File.join(Site::ROOT, "assets/css/home.css"))
    [".bar a", ".medallion", ".medallion small"].each do |sel|
      assert_match(/text-shadow: var\(--outline\)/, css[/^\s*#{Regexp.escape(sel)} \{[^}]*\}/].to_s, sel)
    end
  end

  def test_below_the_picture
    d = home
    assert_equal ["/manual/", "/faq/#parents", "/contact/"], d.css(".promos a").map { _1["href"] }
  end
end
