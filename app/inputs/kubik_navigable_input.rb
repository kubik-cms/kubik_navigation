# frozen_string_literal: true

class KubikNavigableInput < Formtastic::Inputs::StringInput
  include Kubik::NavigableLinkEditorHelper

  def to_html
    input_wrapping do
      label_html <<
        template.render(
          partial: "kubik/shared/navigable_link_editor",
          locals: editor_locals,
        )
    end
  end

  private

  def current
    @current ||= begin
      raw = object.public_send(method)
      hash = raw.is_a?(String) ? (JSON.parse(raw) rescue {}) : (raw || {})
      hash.with_indifferent_access
    end
  end

  def editor_locals
    {
      field_name: "#{object_name}[#{method}]",
      current: current,
      summary_text: kubik_navigable_link_summary(current),
      ui_mode: kubik_navigable_ui_mode(current),
      include_text_target: false,
      target_options: [["Same tab", ""]],
      rel_options: [["None", ""]],
      filter_options_json: kubik_navigable_filter_options_json,
      search_url: kubik_navigable_search_url,
      link_status: nil,
      field_hint: nil,
      widget_sync: false,
      style_option_pairs: navigable_style_option_pairs,
    }
  end

  def navigable_style_option_pairs
    return KubikWysiwyg::LinkStyle.default_pairs if defined?(KubikWysiwyg::LinkStyle)

    [["Default", ""]]
  rescue StandardError
    [["Default", ""]]
  end
end
