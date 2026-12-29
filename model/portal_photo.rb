# -*- coding: utf-8 -*-

module Plugin::Portal
  class TiltPhoto < Diva::Model
    include Diva::Model::PhotoMixin

    field.has :head, Diva::Model
    field.has :tail, Diva::Model

    # tiltしたpixbufを作成するDeferredを返す
    def download_pixbuf(width:, height:)
      head_width, head_height = (width * 0.9).to_i, (height * 0.9).to_i

      Delayer::Deferred.when(
        head.download_pixbuf(width: head_width, height: head_height),
        tail.download_pixbuf(width: (width * 0.65).to_i, height: (height * 0.65).to_i)
      ).next{|head_pixbuf, tail_pixbuf|
        surface = Cairo::ImageSurface.new(Cairo::FORMAT_ARGB32, width, height)
        context = Cairo::Context.new(surface)
        # 背景色
        context.save do
          context.set_source_rgb(1.0, 1.0, 1.0)
          context.rectangle(0,0,width,height)
          context.fill
        end
        # 2つ目以降のアカウントのアイコン
        context.save do
          context.set_source_pixbuf(tail_pixbuf)
          context.paint
        end
        # 1つめのアカウントのアイコン
        # 正方形の左上が少し欠けた五角形で切り取る
        context.save do
          context.translate(width - head_width, height - head_height)
          context.move_to(head_width * 0.25, 0)
          context.line_to(head_width, 0)
          context.line_to(head_width, head_height)
          context.line_to(0, head_height)
          context.line_to(0, head_height * 0.25)
          context.close_path
          context.set_source_pixbuf(head_pixbuf)
          context.fill
        end
        surface.to_pixbuf
      }
    end

    def download(*rest, &proc)
      head.download(*rest, &proc)
    end

    def completed?(*rest, &proc)
      head.completed?(*rest, &proc)
    end

    def downloading?(*rest, &proc)
      head.downloading?(*rest, &proc)
    end

    def ready?(*rest, &proc)
      head.ready?(*rest, &proc)
    end

    def local?
      false
    end
  end
end
