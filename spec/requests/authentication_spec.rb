require "rails_helper"

RSpec.describe "Authentication", type: :request do
  it "registers a regular user and signs them in" do
    expect do
      post users_path, params: {
        user: {
          name: "Taylor Wong",
          email: "taylor.wong@student.cuhk.edu.hk",
          password: "SyntheticPass123!",
          password_confirmation: "SyntheticPass123!"
        }
      }
    end.to change(User, :count).by(1)

    expect(response).to redirect_to(items_path)
    follow_redirect!
    expect(response.body).to include("Taylor Wong")
  end

  it "rejects invalid registration input" do
    post users_path, params: {
      user: { name: "", email: "not-an-email", password: "short", password_confirmation: "" }
    }

    expect(response).to have_http_status(:unprocessable_content)
    expect(response.body).to include("Please correct")
  end

  it "signs in a staff user and directs them to the staff workspace" do
    staff = create(:staff_user)
    post session_path, params: { email: staff.email, password: "DemoPass123!" }

    expect(response).to redirect_to(staff_root_path)
  end

  it "rejects invalid credentials" do
    user = create(:user)
    post session_path, params: { email: user.email, password: "incorrect" }

    expect(response).to have_http_status(:unprocessable_content)
    expect(response.body).to include("Invalid CUHK email or password")
  end

  it "signs out" do
    user = create(:user)
    post session_path, params: { email: user.email, password: "DemoPass123!" }
    delete session_path

    expect(response).to redirect_to(root_path)
    follow_redirect!
    expect(response.body).to include("Sign in")
  end
end
