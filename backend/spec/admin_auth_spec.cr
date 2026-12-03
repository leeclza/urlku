require "./spec_helper"

describe Urlku::AdminAuth do
  auth = Urlku::AdminAuth.new("admin", "rahasia", "secret")

  it "issues a token only for the right credentials" do
    auth.login("admin", "salah").should be_nil
    auth.login("bukan", "rahasia").should be_nil
    token = auth.login("admin", "rahasia").not_nil!
    auth.valid?(token).should be_true
  end

  it "rejects tampered, expired or missing tokens" do
    token = auth.login("admin", "rahasia").not_nil!
    auth.valid?(nil).should be_false
    auth.valid?(token + "0").should be_false
    exp, _, sig = token.partition('.')
    auth.valid?("#{exp.to_i64 + 1000}.#{sig}").should be_false
    expired = Urlku::AdminAuth.new("admin", "rahasia", "secret", -1.seconds)
    expired.valid?(expired.login("admin", "rahasia")).should be_false
  end

  it "is disabled without credentials" do
    off = Urlku::AdminAuth.new("", "", "")
    off.enabled?.should be_false
    off.login("", "").should be_nil
  end
end

describe "admin API" do
  it "returns 503 when admin login is not configured" do
    request("POST", "/api/admin/login", {username: "a", password: "b"}.to_json).status_code.should eq(503)
    request("GET", "/api/admin/me").status_code.should eq(503)
  end
end
