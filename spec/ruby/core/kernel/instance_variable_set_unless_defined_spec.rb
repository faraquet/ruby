require_relative '../../spec_helper'

ruby_version_is "4.1" do
  describe "Kernel#instance_variable_set_unless_defined" do
    before :each do
      @obj = Object.new
    end

    it "stores and returns the result of calling the block with no arguments" do
      value = Object.new
      @obj.instance_variable_set_unless_defined("@value", &-> { value }).should.equal?(value)
      @obj.instance_variable_get(:@value).should.equal?(value)
    end

    it "skips the block for existing values, including false and nil" do
      [true, false, nil].each do |value|
        @obj.instance_variable_set(:@value, value)
        @obj.instance_variable_set_unless_defined(:@value) { raise "unexpected yield" }.should.equal?(value)
      end
    end

    it "leaves the variable undefined if the block raises" do
      -> { @obj.instance_variable_set_unless_defined(:@value) { raise "oops" } }.should.raise(RuntimeError, "oops")
      @obj.instance_variable_defined?(:@value).should == false
      @obj.instance_variable_set_unless_defined(:@value) { 42 }.should == 42
    end

    it "validates the name before calling the block" do
      -> { @obj.instance_variable_set_unless_defined(:value) { raise } }.should.raise(NameError)
      -> { @obj.instance_variable_set_unless_defined("@0") { raise } }.should.raise(NameError)
      -> { @obj.instance_variable_set_unless_defined(1) { raise } }.should.raise(TypeError)
    end

    it "requires a block even if the variable is already defined" do
      -> { @obj.instance_variable_set_unless_defined(:@value) }.should.raise(LocalJumpError)
      @obj.instance_variable_set(:@value, false)
      -> { @obj.instance_variable_set_unless_defined(:@value) }.should.raise(LocalJumpError)
    end

    it "can read an existing value on a frozen object but cannot set a new one" do
      @obj.instance_variable_set(:@value, nil)
      @obj.freeze
      @obj.instance_variable_set_unless_defined(:@value) { raise "unexpected yield" }.should == nil
      -> { @obj.instance_variable_set_unless_defined(:@other) { 42 } }.should.raise(FrozenError)
    end
  end
end
