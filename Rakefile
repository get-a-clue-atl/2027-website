require "rake/testtask"

Rake::TestTask.new(:test_site) do |t|
  t.libs << "test"
  t.pattern = "test/**/*_test.rb"
end

task :test_js do
  # ponytail: skip until Task 3 adds test/js/
  Dir.exist?("test/js") ? sh("node --test test/js/") : puts("test/js/ missing, skipping JS tests")
end

task test: %i[test_site test_js]
task default: :test
