module ApplicationHelper
  def menu_link_with_count(title, count, url, options = {}, &block)
    if block
      options, url, count, title = url, count, title, capture(&block)
    end
    tag.li class: "fr-sidemenu__item item-with-tag #{options[:class]}" do
      active_link_to(url, options.deep_merge(class: 'fr-sidemenu__link', class_active: 'fr-sidemenu__item--active', data: { turbo: false })) do
       title
     end + tag.span("#{count}", class: "fr-tag fr-ml-2v", id: "counter-#{options[:name]}")
    end
  end

  # Inspiré de https://github.com/jumph4x/canonical-rails
  def canonical_tags
    capture do
      concat tag.link(href: canonical_url, rel: :canonical)
      concat tag.meta(property: 'og:url', content: canonical_url)
      og_image = content_for?(:og_image) ? content_for(:og_image) : image_url('logo-ce.png')
      concat tag.meta(property: 'og:image', content: og_image)
    end
  end

  def path_without_html_extension
    return '' if request.path == '/'
    request.path.sub(/\.html$/, '')
  end

  def canonical_url
    @canonical_url ||= "#{canonical_base_url}#{path_without_html_extension}"
  end

  def canonical_base_url
    raw ENV['PRODUCTION_HOST_NAME']
  end

  def to_new_window_title(title)
    [title, t('to_new_window')].join(' - ')
  end

  def spam_trap_fields
    # Override the HoneypotGuard implementation
    # to localize the label and add the nonce in the style tag. See #4341.
    honeypot_html = content_tag(:div, class: "hp-field") do
      label_tag(HoneypotGuard.honeypot_field, t('honeypot_captcha.comment')) +
        text_field_tag(HoneypotGuard.honeypot_field, nil, autocomplete: "off")
    end

    timestamp_html = hidden_field_tag(HoneypotGuard.timestamp_field, Time.now.to_i)

    honeypot_html + timestamp_html
  end

  # Format a hash of i18n key/values as data attributes to pass to a stimulus controller
  def i18n_stimulus_values(controller, scope)
    I18n.t(scope).transform_keys { |key| "data-#{controller.dasherize}-#{key.to_s.dasherize}-value" }
  end

  def email_status_tag(thing_with_email, link: true)
    return unless current_user&.is_admin?

    status = thing_with_email.known_email_status
    return if status.blank?

    icon = {
      ko: "ri-mail-close-fill",
      ok: "ri-mail-check-fill",
      unknown: "ri-mail-fill",
      warning: "ri-mail-close-fill"
    }[status]
    title = SentMessage.human_attribute_value(:status, status, context: :long)

    if link
      tag.sup do
        path = admin_sent_messages_path('q[to_eq]': thing_with_email.email)
        link_to "", path, class: "#{icon} tag--email-status", title: title, data: { status: status, turbo: false }
      end
    else
      tag.span tag.sup class: "#{icon} tag--email-status", title: title, data: { status: status }
    end
  end

  def invitation_not_accepted_tag(users)
    return if Array(users).none?(&:invitation_not_accepted?)

    tag.sup class: 'picto ri-mail-forbid-line', 'aria-hidden': 'true', title: t('helpers.invitation_not_accepted')
  end
end
