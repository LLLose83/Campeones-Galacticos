package buttons
{
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   
   public class SoundButton extends MovieClip
   {
      
      public var mute:SoundBtnHud;
      
      public var unmute:MuteBtnHud;
      
      private var _muteBtn:RollOutBtn;
      
      private var _unmuteBtn:RollOutBtn;
      
      private var _onButtonClick:Function;
      
      public function SoundButton()
      {
         super();
         this._muteBtn = RollOutBtn(getChildByName("mute"));
         this._unmuteBtn = RollOutBtn(getChildByName("unmute"));
         this._muteBtn.HitArea.addEventListener(MouseEvent.CLICK,this.onMuteClick);
         this._unmuteBtn.HitArea.addEventListener(MouseEvent.CLICK,this.onUnMuteClick);
      }
      
      private function onMuteClick(param1:MouseEvent) : void
      {
         if(this._onButtonClick != null)
         {
            this._onButtonClick(true);
         }
      }
      
      private function onUnMuteClick(param1:MouseEvent) : void
      {
         if(this._onButtonClick != null)
         {
            this._onButtonClick(false);
         }
      }
      
      public function set onButtonClick(param1:Function) : void
      {
         this._onButtonClick = param1;
      }
      
      public function SoundMuted(param1:Boolean) : void
      {
         this._muteBtn.visible = !param1;
         this._unmuteBtn.visible = param1;
      }
   }
}

