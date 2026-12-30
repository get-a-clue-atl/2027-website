require "test_helper"

class SectionsTest < Minitest::Test
  def html(path, **o) = Site.html(Site.build(**o), path)

  def test_register_form_before
    d = html("/register/")
    form = d.at_css("form")
    assert_equal "https://formspree.io/f/xdkaaooo", form["action"]
    assert_equal "post", form["method"].downcase
    required = form.css("[required]").map { _1["name"] }
    assert_equal %w[team-name captain-name email agree-to-pay], required
    assert_equal "email", form.at_css('[name="email"]')["type"]
    %w[band-member captain-payment].each { |n| refute form.at_css(%([name="#{n}"]))["required"], "#{n} must be optional" }
    ids = form.css("[id]").map { _1["id"] }
    assert_equal ids.uniq, ids, "2025 bug: checkboxes shared one id"
    form.css("label[for]").each { |l| assert form.at_css("##{l['for']}"), "label for=#{l['for']} has no input" }
    assert_includes d.text, "$50 per team"
  end

  def test_register_closed_after_before
    %w[game after].each do |ph|
      d = html("/register/", config: {"phase" => ph})
      assert_nil d.at_css("form")
      assert_includes d.text, "Registration is closed"
    end
  end

  def test_registration_can_close_before_game_day
    d = html("/register/", config: {"registration" => {"open" => false}})
    assert_nil d.at_css("form")
    assert_includes d.text, "Registration is closed"
    assert_nil d.at_css('main a[href="/register/"]'), "no button back to this same page"
  end

  def test_manual_by_phase # Review Focus 5
    assert_nil html("/manual/").at_css('a[href$=".pdf"]')
    assert_includes html("/manual/").text, "available when the hunt begins"
    missing = html("/manual/", config: {"phase" => "game"})
    assert_nil missing.at_css('a[href$=".pdf"]')
    assert_includes missing.text, "arriving any minute"
    ready = html("/manual/", config: {"phase" => "game"}, files: {"assets/manual.pdf" => "%PDF-1.4"})
    assert ready.at_css('a[href="/assets/manual.pdf"][download]')
  end

  def test_hotline_is_on_contact_on_game_day_only
    hotline = ->(d) { d.css('a[href^="tel:"], a[href^="sms:"]').map { _1["href"] } }
    %w[before after].each { |ph| assert_empty hotline.(html("/contact/", config: {"phase" => ph})), ph }
    game = {"phase" => "game", "hunt" => {"hotline" => "404-555-0100"}}
    assert_equal %w[tel:404-555-0100 sms:404-555-0100], hotline.(html("/contact/", config: game))
    assert_empty hotline.(html("/", config: game))
  end

  def test_contact_links
    hrefs = html("/contact/").css("main a").map { _1["href"] }
    %w[https://instagram.com/getaclueatl https://x.com/getaclueatl https://bsky.app/profile/getaclue.bsky.social
       mailto:getaclueatl@gmail.com].each { assert_includes hrefs, _1 }
    refute_includes hrefs, "/clifford/", "the Raven/Clifford bit didn't carry over"
  end
end
