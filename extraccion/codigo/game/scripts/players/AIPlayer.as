package players
{
   import battle.Battle;
   import players.aliens.Alien;
   import players.aliens.AlienInfo;
   import players.effects.EffectsFactory;
   import players.items.Inventory;
   import players.items.Item;
   import players.skills.Skill;
   
   public class AIPlayer
   {
      
      private var _inventory:Inventory;
      
      private var _battle:Battle;
      
      private var _battleAliens:Vector.<Alien>;
      
      public function AIPlayer(param1:Battle)
      {
         super();
         this._battle = param1;
      }
      
      public function CreateInventory(param1:String) : void
      {
         var _loc2_:Array = null;
         var _loc3_:String = null;
         this._inventory = new Inventory();
         if(param1 != "")
         {
            _loc2_ = param1.split(",");
            for each(_loc3_ in _loc2_)
            {
               this._inventory.AddItem(_loc3_);
            }
         }
      }
      
      public function CreateAliensForBattle(param1:Vector.<AlienInfo>) : Vector.<Alien>
      {
         var _loc2_:AlienInfo = null;
         this._battleAliens = new Vector.<Alien>();
         for each(_loc2_ in param1)
         {
            this._battleAliens.push(new Alien(2,_loc2_));
         }
         return this._battleAliens;
      }
      
      public function ChooseNextAlien() : int
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         var _loc3_:Alien = null;
         _loc3_ = this._battle.GetPlayerAlien(2);
         _loc2_ = 0;
         _loc1_ = -1;
         while(_loc2_ < this._battleAliens.length && _loc1_ == -1)
         {
            if(this._battleAliens[_loc2_].currentHp > 0 && this._battleAliens[_loc2_] != _loc3_)
            {
               _loc1_ = _loc2_;
            }
            else
            {
               _loc2_++;
            }
         }
         return _loc1_;
      }
      
      public function ChooseAction() : void
      {
         var _loc1_:Alien = null;
         var _loc2_:Alien = null;
         var _loc3_:Vector.<Skill> = null;
         var _loc4_:Boolean = false;
         var _loc5_:Number = NaN;
         var _loc6_:Number = NaN;
         var _loc7_:Number = NaN;
         var _loc8_:Number = NaN;
         var _loc9_:Number = NaN;
         var _loc10_:Number = NaN;
         var _loc11_:Boolean = false;
         var _loc12_:int = 0;
         _loc1_ = this._battle.GetPlayerAlien(2);
         _loc2_ = this._battle.GetPlayerAlien(1);
         _loc4_ = true;
         _loc5_ = _loc1_.currentHp / _loc1_.hp;
         _loc6_ = _loc1_.currentMp / _loc1_.mp;
         _loc7_ = _loc2_.currentHp / _loc2_.hp;
         _loc11_ = !this._battle.isActiveAlienAffectedByEffect(EffectsFactory.PARALYZE);
         if(_loc11_)
         {
            if(_loc7_ < 0.3)
            {
               _loc8_ = 1;
               _loc9_ = 0;
            }
            else if(_loc5_ > 0.75)
            {
               _loc8_ = 0.8;
               _loc9_ = 1;
            }
            else if(_loc5_ > 0.4)
            {
               if(_loc6_ < 0.2)
               {
                  _loc8_ = 0.3;
                  _loc9_ = 1;
               }
               else
               {
                  _loc8_ = 0.7;
                  _loc9_ = 0.9;
               }
            }
            else
            {
               _loc8_ = 0.8;
               _loc9_ = 0;
            }
         }
         else
         {
            _loc8_ = 0;
            _loc9_ = 0.6;
         }
         while(_loc4_)
         {
            _loc10_ = Math.random();
            if(_loc10_ < _loc8_)
            {
               if(_loc11_)
               {
                  _loc4_ = false;
                  _loc3_ = _loc1_.SearchSkillsByType(Skill.ATTACK,_loc1_.currentMp);
                  this._battle.AlienUsedSkill(_loc3_[Math.ceil(Math.random() * _loc3_.length) - 1]);
               }
            }
            else if(_loc10_ < _loc9_)
            {
               if(!this._battle.isActiveAlienAffectedByEffect(EffectsFactory.TAUNT))
               {
                  _loc4_ = false;
                  _loc3_ = _loc1_.SearchSkillsByType(Skill.DEFENSE,_loc1_.currentMp);
                  this._battle.AlienUsedSkill(_loc3_[Math.ceil(Math.random() * _loc3_.length) - 1]);
               }
            }
            else if(!this._battle.isActiveAlienAffectedByEffect(EffectsFactory.TRAPPED))
            {
               _loc12_ = this.ChooseNextAlien();
               if(_loc12_ != -1)
               {
                  _loc4_ = false;
                  this._battle.SwapAlien(2,_loc12_);
               }
            }
         }
      }
      
      private function GetRandomItem() : Item
      {
         var _loc1_:Item = null;
         if(this._inventory.items.length > 0)
         {
            return this._inventory.items[Math.ceil(Math.random() * this._inventory.items.length) - 1];
         }
         return _loc1_;
      }
      
      public function get inventory() : Inventory
      {
         return this._inventory;
      }
      
      public function Destroy() : void
      {
         var _loc1_:Alien = null;
         this._inventory = null;
         this._battle = null;
         for each(_loc1_ in this._battleAliens)
         {
            _loc1_.Destroy();
         }
         this._battleAliens = null;
      }
   }
}

