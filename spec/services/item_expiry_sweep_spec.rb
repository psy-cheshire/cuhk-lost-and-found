require "rails_helper"

RSpec.describe ItemExpirySweep do
  it "runs the expiry sweep at most once per cache interval" do
    cache = ActiveSupport::Cache::MemoryStore.new
    allow(Rails).to receive(:cache).and_return(cache)
    allow(Item).to receive(:expire_due!)

    2.times { described_class.call }

    expect(Item).to have_received(:expire_due!).once
  end
end
