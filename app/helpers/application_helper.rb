module ApplicationHelper
  STATUS_LABELS = {
    "available" => "Available",
    "claim_pending" => "Claim pending",
    "collected" => "Collected",
    "expired" => "Expired",
    "pending" => "Pending review",
    "approved" => "Approved",
    "rejected" => "Rejected"
  }.freeze

  def status_badge(status)
    content_tag(:span, STATUS_LABELS.fetch(status, status.humanize), class: "status status-#{status}")
  end

  def page_title(title)
    content_for(:title, "#{title} | CUHK Lost & Found")
  end
end
