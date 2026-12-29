package ui
{
   import buttons.RollOutBtn;
   import buttons.SoundButton;
   import flash.display.Bitmap;
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.geom.Point;
   import flash.text.TextField;
   import players.effects.EffectsFactory;
   import txt.TextLoader;
   import view.ScreenModifier;
   
   public class UIShop extends UIWidget
   {
      
      private var _itemsShop:MovieClip;
      
      private var _shopIndexOffset:int;
      
      private var _optionsData:Array;
      
      private var _buyingIndex:int;
      
      private var _optionsInfo:MovieClip;
      
      private var POINT_ZERO:Point;
      
      private var _blurBitmap:Bitmap;
      
      public function UIShop(param1:MovieClip, param2:int = -1)
      {
         super(param1,param2);
         RollOutBtn(View.getChildByName("close_btn")).clickSoundId = "ClickSnd";
         this._itemsShop = MovieClip(_view.getChildByName("shop"));
         this._optionsInfo = MovieClip(_view.getChildByName("optionInfo"));
         this.POINT_ZERO = new Point();
         this._optionsInfo.mouseChildren = false;
         this._optionsInfo.mouseEnabled = false;
         Sfx.AddSoundButton(SoundButton(View.getChildByName("sound_btn")));
      }
      
      override public function OnFadeInOver(param1:Event) : void
      {
         super.OnFadeInOver(param1);
         this.AddButtonsEventListeners();
      }
      
      private function AddButtonsEventListeners() : void
      {
         RollOutBtn(View.getChildByName("accept_btn")).HitArea.addEventListener(MouseEvent.CLICK,this.OnAcceptButtonClick);
         RollOutBtn(View.getChildByName("close_btn")).HitArea.addEventListener(MouseEvent.CLICK,this.OnCloseButtonClick);
         this.AddShopMenuListeners();
      }
      
      private function RemoveListenersFromButtons() : void
      {
         RollOutBtn(View.getChildByName("accept_btn")).HitArea.removeEventListener(MouseEvent.CLICK,this.OnAcceptButtonClick);
         RollOutBtn(View.getChildByName("close_btn")).HitArea.removeEventListener(MouseEvent.CLICK,this.OnCloseButtonClick);
         this.RemoveShopMenuListeners();
      }
      
      private function OnAcceptButtonClick(param1:MouseEvent) : void
      {
         this.RemoveListenersFromButtons();
         this.FadeOut();
      }
      
      private function OnCloseButtonClick(param1:MouseEvent) : void
      {
         this.RemoveListenersFromButtons();
         this.FadeOut();
      }
      
      override public function FadeIn() : void
      {
         this.SetUpScreen();
         UIFactory.Instance.Map.PopUpOpen();
         super.FadeIn();
      }
      
      private function SetUpScreen() : void
      {
         this._optionsInfo.visible = false;
         this.UpdatePlayerGold();
         this._shopIndexOffset = 0;
         this._optionsData = JasonConfigLoader.Instance.data.shop.options as Array;
         this.FiltrateAvailableAliens();
         this.UpdateOptionsScroll();
         this.UpdateInventory();
      }
      
      private function FiltrateAvailableAliens() : void
      {
         var _loc1_:int = 0;
         var _loc2_:Object = null;
         var _loc3_:Array = null;
         var _loc4_:String = null;
         _loc3_ = new Array();
         _loc4_ = String(JasonConfigLoader.Instance.data.availablealienslist);
         _loc1_ = 0;
         while(_loc1_ < this._optionsData.length)
         {
            _loc2_ = this._optionsData[_loc1_];
            if(_loc2_.type == "alien")
            {
               if(_loc4_.indexOf(String(_loc2_.id)) != -1)
               {
                  _loc3_.push(_loc2_);
               }
            }
            else
            {
               _loc3_.push(_loc2_);
            }
            _loc1_++;
         }
         this._optionsData = _loc3_;
      }
      
      private function UpdateInventory() : void
      {
         var _loc1_:MovieClip = null;
         var _loc2_:Array = null;
         var _loc3_:MovieClip = null;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:String = null;
         _loc1_ = MovieClip(_view.getChildByName("inventory"));
         _loc2_ = JasonConfigLoader.Instance.data.shop.inventoryorder as Array;
         _loc4_ = 1;
         while(_loc4_ <= _loc1_.numChildren)
         {
            _loc3_ = MovieClip(_loc1_.getChildByName("option" + _loc4_));
            if(_loc4_ <= _loc2_.length)
            {
               _loc6_ = String(_loc2_[_loc4_ - 1]);
               _loc5_ = GameManager.Instance.player.inventory.GetItemAmount(_loc6_);
               MovieClip(_loc3_.getChildByName("icon_container")).gotoAndStop(_loc6_);
               if(_loc5_ == 0)
               {
                  _loc3_.gotoAndStop("off");
               }
               else
               {
                  TextField(MovieClip(_loc3_.getChildByName("amount")).getChildByName("amount")).text = "X" + String(_loc5_);
                  _loc3_.gotoAndStop("on");
               }
            }
            else
            {
               _loc3_.gotoAndStop("empty");
            }
            _loc4_++;
         }
      }
      
      private function onAlienConfirmation(param1:int = 1) : void
      {
         var _loc2_:Object = null;
         var _loc3_:int = 0;
         _loc2_ = this._optionsData[this._buyingIndex];
         _loc3_ = param1 * int(_loc2_.price);
         GameManager.Instance.player.gold -= _loc3_;
         Persistence.setValue("playerGold",GameManager.Instance.player.gold);
         GameManager.Instance.player.AddNewAlien(String(_loc2_.id));
         UIFactory.Instance.Map.UpdatePlayerGold();
         this.ShowNewFxMenu();
         Sfx.PlaySound("ShopBuyItemSnd");
         this.UpdatePlayerGold();
         this.UpdateOptionsScroll();
      }
      
      private function onItemConfirmation(param1:int = 1) : void
      {
         var _loc2_:Object = null;
         var _loc3_:int = 0;
         _loc2_ = this._optionsData[this._buyingIndex];
         _loc3_ = param1 * int(_loc2_.price);
         GameManager.Instance.player.gold -= _loc3_;
         Persistence.setValue("playerGold",GameManager.Instance.player.gold);
         GameManager.Instance.player.inventory.AddItem(String(_loc2_.id),param1,true);
         UIFactory.Instance.Map.UpdatePlayerGold();
         this.ShowNewFxInventory(String(_loc2_.id));
         Sfx.PlaySound("ShopBuyItemSnd");
         this.UpdatePlayerGold();
         this.UpdateOptionsScroll();
         this.UpdateInventory();
      }
      
      private function ShowNewFxMenu() : void
      {
         var _loc1_:int = 0;
         var _loc2_:MovieClip = null;
         if(String(this._optionsData[this._buyingIndex].type) == "item")
         {
            _loc2_ = MovieClip(MovieClip(MovieClip(this._itemsShop.getChildByName("option" + (this._buyingIndex - this._shopIndexOffset + 1))).getChildByName("itemOption")).getChildByName("new_fx"));
         }
         else
         {
            _loc2_ = MovieClip(MovieClip(MovieClip(this._itemsShop.getChildByName("option" + (this._buyingIndex - this._shopIndexOffset + 1))).getChildByName("alienOption")).getChildByName("new_fx"));
         }
         _loc2_.gotoAndPlay(2);
         _loc2_.visible = true;
      }
      
      private function ShowNewFxInventory(param1:String) : void
      {
         var _loc2_:MovieClip = null;
         var _loc3_:Array = null;
         var _loc4_:MovieClip = null;
         var _loc5_:int = 0;
         var _loc6_:Boolean = false;
         _loc2_ = MovieClip(_view.getChildByName("inventory"));
         _loc3_ = JasonConfigLoader.Instance.data.shop.inventoryorder as Array;
         _loc5_ = 1;
         _loc6_ = true;
         while(_loc5_ <= _loc2_.numChildren && _loc6_)
         {
            _loc4_ = MovieClip(_loc2_.getChildByName("option" + _loc5_));
            if(_loc5_ <= _loc3_.length)
            {
               if(String(_loc3_[_loc5_ - 1]) == param1)
               {
                  _loc6_ = false;
                  MovieClip(_loc4_.getChildByName("new_fx")).gotoAndPlay(2);
                  MovieClip(_loc4_.getChildByName("new_fx")).visible = true;
               }
            }
            _loc5_++;
         }
      }
      
      override public function ShowFadedIn() : void
      {
         super.ShowFadedIn();
      }
      
      override public function Hide() : void
      {
         this.RemoveListenersFromButtons();
         super.Hide();
      }
      
      override public function FadeOut() : void
      {
         UIFactory.Instance.Map.PopUpClose();
         this.RemoveListenersFromButtons();
         super.FadeOut();
      }
      
      public function UpdatePlayerGold() : void
      {
         TextField(MovieClip(_view.getChildByName("player_gold_info")).getChildByName("gold_number")).text = String(GameManager.Instance.player.gold);
      }
      
      private function AddShopMenuListeners() : void
      {
         var _loc1_:MovieClip = null;
         var _loc2_:int = 0;
         MovieClip(MovieClip(_view.getChildByName("upBtn")).getChildByName("hitArea_mc")).addEventListener(MouseEvent.CLICK,this.onItemsMenuScrollUpClick);
         MovieClip(MovieClip(_view.getChildByName("upBtn")).getChildByName("hitArea_mc")).addEventListener(MouseEvent.MOUSE_OVER,this.onItemsMenuScrollOver);
         MovieClip(MovieClip(_view.getChildByName("upBtn")).getChildByName("hitArea_mc")).addEventListener(MouseEvent.MOUSE_OUT,this.onItemsMenuScrollOut);
         MovieClip(MovieClip(_view.getChildByName("downBtn")).getChildByName("hitArea_mc")).addEventListener(MouseEvent.CLICK,this.onItemsMenuScrollDownClick);
         MovieClip(MovieClip(_view.getChildByName("downBtn")).getChildByName("hitArea_mc")).addEventListener(MouseEvent.MOUSE_OVER,this.onItemsMenuScrollOver);
         MovieClip(MovieClip(_view.getChildByName("downBtn")).getChildByName("hitArea_mc")).addEventListener(MouseEvent.MOUSE_OUT,this.onItemsMenuScrollOut);
         _loc2_ = 1;
         while(_loc2_ <= 6)
         {
            _loc1_ = MovieClip(MovieClip(MovieClip(this._itemsShop.getChildByName("option" + _loc2_)).getChildByName("itemOption")).getChildByName("hitArea_mc"));
            _loc1_.buttonMode = true;
            _loc1_.addEventListener(MouseEvent.CLICK,this.onOptionSelected);
            _loc1_.addEventListener(MouseEvent.ROLL_OVER,this.onOptionRollOver);
            _loc1_.addEventListener(MouseEvent.ROLL_OUT,this.onOptionRollOut);
            MovieClip(MovieClip(MovieClip(this._itemsShop.getChildByName("option" + _loc2_)).getChildByName("itemOption")).getChildByName("base")).addEventListener("outEnd",this.onOptionOutEnd);
            _loc1_ = MovieClip(MovieClip(MovieClip(this._itemsShop.getChildByName("option" + _loc2_)).getChildByName("alienOption")).getChildByName("hitArea_mc"));
            _loc1_.buttonMode = true;
            _loc1_.addEventListener(MouseEvent.CLICK,this.onOptionSelected);
            _loc1_.addEventListener(MouseEvent.ROLL_OVER,this.onOptionRollOver);
            _loc1_.addEventListener(MouseEvent.ROLL_OUT,this.onOptionRollOut);
            MovieClip(MovieClip(MovieClip(this._itemsShop.getChildByName("option" + _loc2_)).getChildByName("alienOption")).getChildByName("base")).addEventListener("outEnd",this.onOptionOutEnd);
            _loc2_++;
         }
      }
      
      private function RemoveShopMenuListeners() : void
      {
         var _loc1_:MovieClip = null;
         var _loc2_:int = 0;
         MovieClip(MovieClip(_view.getChildByName("upBtn")).getChildByName("hitArea_mc")).removeEventListener(MouseEvent.CLICK,this.onItemsMenuScrollUpClick);
         MovieClip(MovieClip(_view.getChildByName("upBtn")).getChildByName("hitArea_mc")).removeEventListener(MouseEvent.MOUSE_OVER,this.onItemsMenuScrollOver);
         MovieClip(MovieClip(_view.getChildByName("upBtn")).getChildByName("hitArea_mc")).removeEventListener(MouseEvent.MOUSE_OUT,this.onItemsMenuScrollOut);
         MovieClip(MovieClip(_view.getChildByName("downBtn")).getChildByName("hitArea_mc")).removeEventListener(MouseEvent.CLICK,this.onItemsMenuScrollDownClick);
         MovieClip(MovieClip(_view.getChildByName("downBtn")).getChildByName("hitArea_mc")).removeEventListener(MouseEvent.MOUSE_OVER,this.onItemsMenuScrollOver);
         MovieClip(MovieClip(_view.getChildByName("downBtn")).getChildByName("hitArea_mc")).removeEventListener(MouseEvent.MOUSE_OUT,this.onItemsMenuScrollOut);
         _loc2_ = 1;
         while(_loc2_ <= 6)
         {
            _loc1_ = MovieClip(MovieClip(MovieClip(this._itemsShop.getChildByName("option" + _loc2_)).getChildByName("itemOption")).getChildByName("hitArea_mc"));
            _loc1_.buttonMode = false;
            _loc1_.removeEventListener(MouseEvent.CLICK,this.onOptionSelected);
            _loc1_.removeEventListener(MouseEvent.ROLL_OVER,this.onOptionRollOver);
            _loc1_.removeEventListener(MouseEvent.ROLL_OUT,this.onOptionRollOut);
            MovieClip(MovieClip(MovieClip(this._itemsShop.getChildByName("option" + _loc2_)).getChildByName("itemOption")).getChildByName("base")).removeEventListener("outEnd",this.onOptionOutEnd);
            _loc1_ = MovieClip(MovieClip(MovieClip(this._itemsShop.getChildByName("option" + _loc2_)).getChildByName("alienOption")).getChildByName("hitArea_mc"));
            _loc1_.buttonMode = false;
            _loc1_.removeEventListener(MouseEvent.CLICK,this.onOptionSelected);
            _loc1_.removeEventListener(MouseEvent.ROLL_OVER,this.onOptionRollOver);
            _loc1_.removeEventListener(MouseEvent.ROLL_OUT,this.onOptionRollOut);
            MovieClip(MovieClip(MovieClip(this._itemsShop.getChildByName("option" + _loc2_)).getChildByName("alienOption")).getChildByName("base")).removeEventListener("outEnd",this.onOptionOutEnd);
            _loc2_++;
         }
      }
      
      private function onItemsMenuScrollOut(param1:MouseEvent) : void
      {
         MovieClip(param1.target.parent).gotoAndPlay("rollOut");
      }
      
      private function onItemsMenuScrollOver(param1:MouseEvent) : void
      {
         Sfx.PlaySound("RollOverSnd");
         MovieClip(param1.target.parent).gotoAndPlay("rollOver");
      }
      
      private function onItemsMenuScrollUpClick(param1:MouseEvent) : void
      {
         Sfx.PlaySound("ScrollUpBtnSnd");
         --this._shopIndexOffset;
         this.UpdateOptionsScroll();
      }
      
      private function onItemsMenuScrollDownClick(param1:MouseEvent) : void
      {
         Sfx.PlaySound("ScrollDownBtnSnd");
         ++this._shopIndexOffset;
         this.UpdateOptionsScroll();
      }
      
      private function onOptionRollOut(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = null;
         _loc2_ = MovieClip(MovieClip(param1.target.parent).getChildByName("base"));
         _loc2_.gotoAndPlay("out");
         this._optionsInfo.gotoAndPlay("OUT");
      }
      
      private function onOptionOutEnd(param1:Event) : void
      {
         MovieClip(param1.target).gotoAndStop("idle");
      }
      
      private function onOptionRollOver(param1:MouseEvent) : void
      {
         var _loc2_:int = 0;
         var _loc3_:MovieClip = null;
         var _loc4_:Point = null;
         _loc3_ = MovieClip(MovieClip(param1.target.parent).getChildByName("base"));
         _loc3_.gotoAndPlay("over");
         Sfx.PlaySound("RollOverSnd");
         _loc2_ = int(param1.target.parent.parent.name.substr(6,1)) - 1;
         this._buyingIndex = this._shopIndexOffset + _loc2_;
         if(String(this._optionsData[this._buyingIndex].type) == "item")
         {
            this.ShowItemEffects(String(this._optionsData[this._buyingIndex].id));
            _loc4_ = MovieClip(param1.target.parent).localToGlobal(this.POINT_ZERO);
            _loc4_ = _view.globalToLocal(_loc4_);
            this._optionsInfo.x = _loc4_.x + int(ConfigLoader.Instance.Config["ItemInfoOffsetX"]);
            this._optionsInfo.y = _loc4_.y + int(ConfigLoader.Instance.Config["ItemInfoOffsetY"]);
         }
         else
         {
            this._optionsInfo.visible = false;
         }
      }
      
      private function ShowItemEffects(param1:String) : void
      {
         var _loc2_:Object = null;
         var _loc3_:Array = null;
         var _loc4_:int = 0;
         var _loc5_:Boolean = false;
         var _loc6_:String = null;
         var _loc7_:String = null;
         var _loc8_:Object = null;
         var _loc9_:MovieClip = null;
         var _loc10_:MovieClip = null;
         var _loc11_:Array = null;
         var _loc12_:String = null;
         var _loc13_:MovieClip = null;
         var _loc14_:int = 0;
         _loc4_ = 0;
         _loc5_ = true;
         _loc6_ = "";
         _loc3_ = JasonConfigLoader.Instance.data.items;
         while(_loc4_ < _loc3_.length && _loc5_)
         {
            _loc2_ = _loc3_[_loc4_];
            if(_loc2_.id == param1)
            {
               _loc5_ = false;
            }
            else
            {
               _loc4_++;
            }
         }
         if(!_loc5_)
         {
            _loc4_ = 0;
            if(_loc2_.hasOwnProperty("effects"))
            {
               for each(_loc8_ in _loc2_.effects)
               {
                  _loc7_ = EffectsFactory.GetStatsAfectedByEffect(String(_loc8_.id));
                  if(_loc7_ != null)
                  {
                     if(_loc4_ > 0)
                     {
                        _loc6_ += ",";
                     }
                     _loc6_ += _loc7_;
                     _loc4_++;
                  }
               }
            }
            if(_loc6_ == "")
            {
               this._optionsInfo.getChildByName("textDescription").visible = true;
               this._optionsInfo.getChildByName("statsDescription").visible = false;
               TextField(MovieClip(MovieClip(this._optionsInfo.getChildByName("textDescription")).getChildByName("description")).getChildByName("description")).text = String(TextLoader.Instance.Texts[param1 + "ShopDescription"]);
            }
            else
            {
               this._optionsInfo.getChildByName("textDescription").visible = false;
               this._optionsInfo.getChildByName("statsDescription").visible = true;
               _loc9_ = MovieClip(MovieClip(this._optionsInfo.getChildByName("statsDescription")).getChildByName("icons"));
               _loc11_ = _loc6_.split(",");
               _loc4_ = 1;
               while(_loc4_ <= _loc11_.length)
               {
                  _loc10_ = MovieClip(_loc9_.getChildByName("icon" + _loc4_));
                  _loc12_ = String(_loc11_[_loc4_ - 1]).substring(1,String(_loc11_[_loc4_ - 1]).length);
                  _loc14_ = 0;
                  while(_loc14_ < _loc10_.numChildren)
                  {
                     _loc10_.getChildAt(_loc14_).visible = _loc10_.getChildAt(_loc14_).name == _loc12_;
                     _loc14_++;
                  }
                  _loc4_++;
               }
               _loc9_.gotoAndStop("stats" + _loc11_.length);
               TextField(MovieClip(MovieClip(this._optionsInfo.getChildByName("statsDescription")).getChildByName("statText")).getChildByName("shopItemStatsChange")).text = String(TextLoader.Instance.Texts[param1 + "ShopDescription"]);
            }
            this._optionsInfo.visible = true;
            this._optionsInfo.gotoAndPlay("IN");
         }
      }
      
      private function UpdateOptionsScroll() : void
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         if(this._shopIndexOffset + 6 >= this._optionsData.length)
         {
            this._shopIndexOffset = this._optionsData.length - 6;
         }
         if(this._shopIndexOffset < 0)
         {
            this._shopIndexOffset = 0;
         }
         _loc2_ = 1;
         while(_loc2_ <= 6)
         {
            _loc1_ = this._shopIndexOffset + _loc2_ - 1;
            if(String(this._optionsData[_loc1_].type) == "item")
            {
               MovieClip(this._itemsShop.getChildByName("option" + _loc2_)).getChildByName("itemOption").visible = true;
               MovieClip(this._itemsShop.getChildByName("option" + _loc2_)).getChildByName("alienOption").visible = false;
               this.SetUpItemOption(MovieClip(MovieClip(this._itemsShop.getChildByName("option" + _loc2_)).getChildByName("itemOption")),this._optionsData[_loc1_]);
            }
            else
            {
               MovieClip(this._itemsShop.getChildByName("option" + _loc2_)).getChildByName("itemOption").visible = false;
               MovieClip(this._itemsShop.getChildByName("option" + _loc2_)).getChildByName("alienOption").visible = true;
               this.SetUpAlienOption(MovieClip(MovieClip(this._itemsShop.getChildByName("option" + _loc2_)).getChildByName("alienOption")),this._optionsData[_loc1_]);
            }
            _loc2_++;
         }
         if(this._shopIndexOffset > 0)
         {
            MovieClip(MovieClip(_view.getChildByName("upBtn")).getChildByName("base")).gotoAndStop("on");
            MovieClip(MovieClip(_view.getChildByName("upBtn")).getChildByName("hitArea_mc")).buttonMode = true;
            MovieClip(MovieClip(_view.getChildByName("upBtn")).getChildByName("hitArea_mc")).visible = true;
         }
         else
         {
            MovieClip(MovieClip(_view.getChildByName("upBtn")).getChildByName("base")).gotoAndStop("off");
            MovieClip(MovieClip(_view.getChildByName("upBtn")).getChildByName("hitArea_mc")).buttonMode = false;
            MovieClip(MovieClip(_view.getChildByName("upBtn")).getChildByName("hitArea_mc")).visible = false;
         }
         if(this._shopIndexOffset + 6 < this._optionsData.length)
         {
            MovieClip(MovieClip(_view.getChildByName("downBtn")).getChildByName("hitArea_mc")).visible = true;
            MovieClip(MovieClip(_view.getChildByName("downBtn")).getChildByName("hitArea_mc")).buttonMode = true;
            MovieClip(MovieClip(_view.getChildByName("downBtn")).getChildByName("base")).gotoAndStop("on");
         }
         else
         {
            MovieClip(MovieClip(_view.getChildByName("downBtn")).getChildByName("hitArea_mc")).visible = false;
            MovieClip(MovieClip(_view.getChildByName("downBtn")).getChildByName("hitArea_mc")).buttonMode = false;
            MovieClip(MovieClip(_view.getChildByName("downBtn")).getChildByName("base")).gotoAndStop("off");
         }
      }
      
      private function SetUpAlienOption(param1:MovieClip, param2:Object) : void
      {
         var _loc3_:MovieClip = null;
         _loc3_ = MovieClip(param1.getChildByName("base"));
         MovieClip(_loc3_.getChildByName("icon_container")).gotoAndStop(String(param2.id));
         TextField(MovieClip(_loc3_.getChildByName("description")).getChildByName("description")).text = String(TextLoader.Instance.Texts[String(param2.id) + "Name"]).toUpperCase();
         if(GameManager.Instance.player.getAlienInfoById(String(param2.id)) != null)
         {
            param1.getChildByName("hitArea_mc").visible = false;
            _loc3_.gotoAndStop("full");
         }
         else if(param2.lvl > GameManager.Instance.player.level)
         {
            param1.getChildByName("hitArea_mc").visible = false;
            TextField(MovieClip(_loc3_.getChildByName("levelInfo")).getChildByName("levelNumber")).text = String(param2.lvl);
            _loc3_.gotoAndStop("block");
         }
         else
         {
            param1.getChildByName("hitArea_mc").visible = true;
            TextField(MovieClip(_loc3_.getChildByName("cost")).getChildByName("cost")).text = String(param2.price);
            _loc3_.gotoAndStop("idle");
         }
         MovieClip(_loc3_.getChildByName("icon_container")).gotoAndStop(String(param2.id));
      }
      
      private function SetUpItemOption(param1:MovieClip, param2:Object) : void
      {
         var _loc3_:MovieClip = null;
         _loc3_ = MovieClip(param1.getChildByName("base"));
         MovieClip(_loc3_.getChildByName("icon_container")).gotoAndStop(String(param2.id));
         TextField(MovieClip(_loc3_.getChildByName("description")).getChildByName("description")).text = String(TextLoader.Instance.Texts["Item_" + String(param2.id) + "_Name"]).toUpperCase();
         if(GameManager.Instance.player.inventory.GetItemAmount(String(param2.id)) >= 99)
         {
            param1.getChildByName("hitArea_mc").visible = false;
            _loc3_.gotoAndStop("full");
         }
         else if(param2.lvl > GameManager.Instance.player.level)
         {
            param1.getChildByName("hitArea_mc").visible = false;
            TextField(MovieClip(_loc3_.getChildByName("levelInfo")).getChildByName("levelNumber")).text = String(param2.lvl);
            _loc3_.gotoAndStop("block");
         }
         else
         {
            param1.getChildByName("hitArea_mc").visible = true;
            TextField(MovieClip(_loc3_.getChildByName("cost")).getChildByName("cost")).text = String(param2.price);
            _loc3_.gotoAndStop("idle");
         }
         MovieClip(_loc3_.getChildByName("icon_container")).gotoAndStop(String(param2.id));
      }
      
      private function onOptionSelected(param1:MouseEvent) : void
      {
         var _loc2_:int = 0;
         var _loc3_:String = null;
         Sfx.PlaySound("ClickSnd");
         _loc2_ = int(param1.target.parent.parent.name.substr(6,1)) - 1;
         this._buyingIndex = this._shopIndexOffset + _loc2_;
         this._optionsInfo.visible = false;
         if(String(this._optionsData[this._buyingIndex].type) == "item")
         {
            _loc3_ = String(this._optionsData[this._buyingIndex].id);
            UIFactory.Instance.BuyConfirmation.onConfirmation = this.onItemConfirmation;
            UIFactory.Instance.BuyConfirmation.SetUpBuyItem(_loc3_,int(this._optionsData[this._buyingIndex].price),99 - GameManager.Instance.player.inventory.GetItemAmount(_loc3_));
            UIFactory.Instance.BuyConfirmation.FadeIn();
         }
         else
         {
            UIFactory.Instance.BuyConfirmation.onConfirmation = this.onAlienConfirmation;
            UIFactory.Instance.BuyConfirmation.SetUpBuyAlien(String(this._optionsData[this._buyingIndex].id),int(this._optionsData[this._buyingIndex].price));
            UIFactory.Instance.BuyConfirmation.FadeIn();
         }
      }
      
      private function BlurBack(param1:Number) : void
      {
         this.RemoveBlur();
         this._blurBitmap = ScreenModifier.CaptureBackground();
         MovieClip(_view.getChildByName("blurContainer")).addChild(this._blurBitmap);
         ScreenModifier.BlurBitmap(this._blurBitmap,param1);
      }
      
      private function UnBlurBack(param1:Number) : void
      {
         if(this._blurBitmap != null)
         {
            ScreenModifier.UnBlurBitmap(this._blurBitmap,param1,this.RemoveBlur);
         }
      }
      
      private function RemoveBlur() : void
      {
         if(this._blurBitmap != null)
         {
            if(this._blurBitmap.parent != null)
            {
               this._blurBitmap.parent.removeChild(this._blurBitmap);
            }
            this._blurBitmap = null;
         }
      }
   }
}

