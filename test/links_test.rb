require "test_helper"

class LinksTest < Minitest::Test
  CLUE = "---\ntitle: Clue the First\norder: 1\nshow: Arthur\nslug: arthur\nemoji: \"📚\"\n---\nBody.\n"
  BUILDS = {
    "before" => {},
    "game" => {config: {"phase" => "game"}, files: {"assets/manual.pdf" => "%PDF"}},
    "after" => {config: {"phase" => "after"}, files: {"_clues/first.md" => CLUE}},
  }

  BUILDS.each do |phase, opts|
    define_method("test_every_internal_link_resolves_#{phase}") do
      broken = broken_links(Site.build(**opts))
      assert_empty broken, "#{phase} build:\n#{broken.join("\n")}"
    end
  end

  def test_every_internal_link_resolves_as_committed # real clues, Manual, and art included
    broken = broken_links(Site.build(real: true))
    assert_empty broken, "as-committed build:\n#{broken.join("\n")}"
  end

  def test_checker_catches_bad_paths_and_fragments
    page = %(---\nlayout: page\ntitle: Bad\n---\n<a href="/nope/">x</a> <a href="/faq/#nope">y</a> <a href="#gone">z</a>\n)
    broken = broken_links(Site.build(files: {"bad.html" => page}))
    assert_equal ["bad/index.html → /nope/", "bad/index.html → /faq/#nope", "bad/index.html → #gone"], broken
  end

  # Every "/..." href or src resolves to a file (or dir/index.html), every #fragment names
  # an id on its target page. http(s), mailto, tel, and sms are someone else's problem.
  def broken_links(dest)
    ids = Hash.new { |h, file| h[file] = Nokogiri::HTML(File.read(file)).css("[id]").map { _1["id"] } }
    Dir.glob("**/*.html", base: dest).sort.flat_map do |rel|
      page = File.join(dest, rel)
      Nokogiri::HTML(File.read(page)).css("[href], [src]").filter_map do |el|
        link = el["href"] || el["src"]
        next if link.match?(/\A(https?:|mailto:|tel:|sms:)/)
        path, frag = link.split("#", 2)
        target = if path.empty? then page
                 elsif path.start_with?("/")
                   full = File.join(dest, path.split("?").first)
                   [full, File.join(full, "index.html")].find { File.file?(_1) }
                 end
        "#{rel} → #{link}" if target.nil? || (frag && !ids[target].include?(frag))
      end
    end
  end
end
