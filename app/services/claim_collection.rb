class ClaimCollection
  class Error < StandardError; end

  def initialize(claim:, reviewer:)
    @claim = claim
    @reviewer = reviewer
  end

  def call
    raise Error, "Only facility staff may record collection." unless reviewer.staff?

    claim.item.with_lock do
      claim.reload
      authorize_reviewer!
      raise Error, "Only an approved claim can be collected." unless claim.approved?

      if claim.item.collected?
        claim.update!(
          status: "collected",
          collected_at: claim.collected_at || claim.item.collected_at || Time.current
        )
        return claim
      end

      raise Error, "The item is not awaiting collection." unless claim.item.claim_pending?

      collected_at = Time.current
      claim.update!(status: "collected", collected_at: collected_at)
      claim.item.update!(status: "collected", collected_at: collected_at)
      claim
    end
  end

  private

  attr_reader :claim, :reviewer

  def authorize_reviewer!
    return if claim.item.facility_id == reviewer.facility_id

    raise Error, "You cannot record collection for another facility."
  end
end
