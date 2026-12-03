require "rails_helper"

RSpec.describe "Sensitive claim parameter filtering" do
  subject(:parameter_filter) do
    ActiveSupport::ParameterFilter.new(Rails.application.config.filter_parameters)
  end

  it "filters claimant contact information and ownership evidence" do
    filtered = parameter_filter.filter(
      "claim" => {
        "contact_information" => "synthetic-private-contact",
        "ownership_evidence" => "synthetic-private-evidence"
      }
    )

    expect(filtered).to eq(
      "claim" => {
        "contact_information" => "[FILTERED]",
        "ownership_evidence" => "[FILTERED]"
      }
    )
  end
end
